#!/bin/bash
# Set up a fresh Mac from this repo. Safe to re-run: every step skips what's
# already done. Run it with:
#   curl -fsSL https://raw.githubusercontent.com/theseifhassan/dotfiles/master/bootstrap.sh | bash
set -euo pipefail

REPO_HTTPS="https://github.com/theseifhassan/dotfiles.git"
REPO_SSH="git@personal.github.com:theseifhassan/dotfiles.git"
SRC="$HOME/Projects/dotfiles"
OP_ADDRESS="skydeo-team.1password.com"

step() { printf '\n==> %s\n' "$*"; }

# The SSH config template only knows these two machines.
HOST=$(scutil --get LocalHostName)
case "$HOST" in
  macmini | macbook) ;;
  *)
    echo "Unknown machine '$HOST'. Add it to home/private_dot_ssh/private_config.tmpl first." >&2
    exit 1
    ;;
esac

step "Xcode Command Line Tools"
if ! xcode-select -p >/dev/null 2>&1; then
  xcode-select --install
  echo "Finish the installer window, then re-run this script."
  exit 0
fi

step "Homebrew"
if [ ! -x /opt/homebrew/bin/brew ]; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(/opt/homebrew/bin/brew shellenv bash)"

step "chezmoi, 1Password and its CLI"
brew install chezmoi
brew install --cask --adopt 1password 1password-cli # adopt: may be installed by hand

step "SSH keys (one per identity; you'll be asked for a passphrase for each)"
mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
for id in work personal login; do
  key="$HOME/.ssh/id_ed25519_$id"
  if [ ! -f "$key" ]; then
    ssh-keygen -t ed25519 -f "$key" -C "$HOST $id"
  fi
  ssh-add --apple-use-keychain "$key"
done

step "1Password CLI account"
# With Settings > Developer > "Integrate with 1Password CLI" on, op sees the
# app's accounts and nothing needs adding.
if ! op account list 2>/dev/null | grep -q "$OP_ADDRESS"; then
  echo "Sign in to the 1Password app and turn on Settings > Developer >"
  echo "Integrate with 1Password CLI, or add the account to the CLI by hand:"
  op account add --address "$OP_ADDRESS"
fi

step "Dotfiles"
if [ -d "$SRC/.git" ]; then
  git -C "$SRC" pull --ff-only
else
  mkdir -p "$(dirname "$SRC")"
  git clone "$REPO_HTTPS" "$SRC"
fi
mkdir -p "$HOME/.config/chezmoi"
[ -f "$HOME/.config/chezmoi/chezmoi.toml" ] ||
  printf 'sourceDir = "%s"\n' "$SRC" > "$HOME/.config/chezmoi/chezmoi.toml"
chezmoi apply -v

# Push over SSH from now on (works once the personal key is on GitHub).
git -C "$SRC" remote set-url origin "$REPO_SSH"

cat <<EOF

==> Done. Finish by hand (see README, "New machine"):

1. GitHub skyseif (work): add as Authentication AND Signing key
$(cat "$HOME/.ssh/id_ed25519_work.pub")

2. Origin: origin ssh-key add ~/.ssh/id_ed25519_work.pub

3. GitHub theseifhassan (personal): add as Authentication AND Signing key
$(cat "$HOME/.ssh/id_ed25519_personal.pub")

4. The other Mac: append to its ~/.ssh/authorized_keys
$(cat "$HOME/.ssh/id_ed25519_login.pub")

5. Add the work and personal keys to home/private_dot_config/git/allowed_signers
   and commit.
EOF
