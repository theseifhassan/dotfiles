# Dotfiles

macOS setup for two Macs, `macmini` and `macbook`, managed with
[chezmoi](https://chezmoi.io). Both machines are full work and personal
environments and get the same config; the few differences are switched on
hostname in templates.

Each Mac applies the repo itself. There is no controller: the MacBook can be
set up and kept current without the mini.

## Layout

Everything chezmoi manages lives in `home/` (`.chezmoiroot` points chezmoi
there). File names use chezmoi's prefixes: `private_` sets mode 0600/0700,
`dot_` becomes `.`, and `.tmpl` files are templates.

| Path in `home/` | What it does |
|---|---|
| `run_onchange_before_10-brew.sh` | The Brewfile: every app and CLI tool, both Macs. Reruns when it changes; installs what's missing, never removes |
| `run_onchange_after_15-installers.sh` | claude, origin and opencode through their own self-updating installers, only if missing |
| `run_onchange_after_20-mise.sh.tmpl` | `mise install` when the mise config changes |
| `run_onchange_after_30-sshd-hardening.sh` | Key-only SSH login (`/etc/ssh/sshd_config.d/200-hardening.conf`, needs sudo when it changes) |
| `run_onchange_after_40-aerospace-reload.sh.tmpl` | Reloads AeroSpace when its config changes |
| `run_after_41-obs-plugins.sh` | Mirrors OBS plugin casks (DroidCam) into the user plugins folder |
| `run_after_50-fonts.sh` | Copies fonts from the private fonts repo into `~/Library/Fonts` |
| `.chezmoiexternal.toml` | fzf-tab, and the private fonts repo (cloned with the personal key) |
| `private_dot_ssh/` | SSH config: work and personal GitHub, Origin, and the other Mac |
| `private_dot_config/git/` | Git config, SSH commit signing, personal routing, `allowed_signers` |
| `private_dot_config/mise/` | Global env and tools (node, bun); secrets from 1Password |
| `private_dot_config/zsh/`, `nvim/`, `rex/`, `aerospace/` | Shell, editor, terminal and window manager |
| `private_dot_claudette/` | The personal Claude account's folder: links to the shared parts of `~/.claude` |

## Everyday use

```bash
chezmoi diff        # what would change in ~
chezmoi apply -v    # write it
chezmoi re-add      # pull edits made in ~ back into home/
```

`chezmoi diff` and `chezmoi apply` read secrets from 1Password, so they ask
to unlock it (Touch ID with the app integration, otherwise the account
password once the 30-minute `op` session has expired).

To add an app or tool, add it to the Brewfile in
`run_onchange_before_10-brew.sh` and apply. Apps that were installed by hand
are adopted, not reinstalled.

Not on Homebrew, install by hand: **Rex**, **Grok Bot**.

## SSH keys and identities

Each Mac has its own three keys, never copied between machines and never in
this repo. Every key has a passphrase, stored in the macOS Keychain.

| Key | Comment | Used for |
|---|---|---|
| `~/.ssh/id_ed25519_work` | `<host> work` | GitHub `skyseif` (auth + signing), Origin |
| `~/.ssh/id_ed25519_personal` | `<host> personal` | GitHub `theseifhassan` (auth + signing), via host `personal.github.com` |
| `~/.ssh/id_ed25519_login` | `<host> login` | Logging in to the other Mac |

Git picks the identity from the remote: `git@github.com:theseifhassan/…` is
rewritten to `personal.github.com` and gets the personal email and signing
key (`personal.gitconfig`); everything else is work. Every commit and tag is
signed. `gh` keeps both accounts in its keyring; a personal repo switches
`gh` to `theseifhassan` with an untracked `mise.local.toml`:

```toml
[env]
GH_TOKEN = "{{ exec(command='gh auth token -u theseifhassan') }}"
```

## Secrets

Secrets are read from 1Password at apply time with `onepasswordRead`, from
the work account (skydeo-team.1password.com). Nothing secret is committed.
The account is named by its ID, which is the same on every Mac (shorthands
differ between the app integration and accounts added by hand). To add a
secret, store it in 1Password and reference it from a template:

```
{{ onepasswordRead "op://<vault>/<item>/<field>" "IQONMIATOZHWHFST76PISFKZH4" | quote }}
```

The 1Password CLI works best with the app integration on (Settings →
Developer → Integrate with 1Password CLI); `op` then unlocks with Touch ID.

## Two Claude accounts

`claude` runs Claude Code on the work account (`~/.claude`), `claudette` on
the personal one (`~/.claudette`). Both are shell functions
(`conf.d/claude.zsh`). Each account keeps its own login (Keychain) and
`.claude.json`; settings, skills, agents, plugins and conversation history
are shared, because `~/.claudette` links to `~/.claude`.

When one account's limit runs out, exit and type the other name with `-c` to
continue the same conversation there. Switching also restarts opencode's
background service on that account, so its Claude Agent connection follows
(a reply in progress in opencode is cut off; continue it with the next
message). The active account is kept in `~/.local/state/claude-account`.

User-level MCP servers live in each account's `.claude.json`, so add them to
both. Never set `CLAUDE_CONFIG_DIR=~/.claude`: the work account is Claude
Code's default and only works with the variable unset.

## New machine

1. Set the machine's name: System Settings → General → Sharing → Local
   hostname, `macmini` or `macbook` (any other name needs a block in
   `home/private_dot_ssh/private_config.tmpl`).
2. Sign in to the App Store and iCloud, then run:

   ```bash
   curl -fsSL https://raw.githubusercontent.com/theseifhassan/dotfiles/master/bootstrap.sh | bash
   ```

   It installs Xcode CLT, Homebrew, chezmoi and 1Password; creates the three
   SSH keys (asking for passphrases); adds the 1Password CLI account; clones
   this repo to `~/Projects/dotfiles`; and runs `chezmoi apply`. Re-run it
   after any step that stops it.
3. Register the keys it prints:
   - work key → GitHub `skyseif`, as an Authentication key and a Signing key
   - work key → Origin: `origin auth login`, then
     `origin ssh-key add ~/.ssh/id_ed25519_work.pub`
   - personal key → GitHub `theseifhassan`, Authentication and Signing
   - login key → the other Mac's `~/.ssh/authorized_keys`
4. Add the new work and personal public keys to
   `home/private_dot_config/git/allowed_signers`, commit and push.
5. By hand, once:
   - Turn on Remote Login: System Settings → General → Sharing.
   - Sign in to Tailscale (the app), and to `gh` with both accounts:
     `gh auth login` twice.
   - Grant AeroSpace the Accessibility permission when it asks.
   - Install Rex and Grok Bot.
   - Log in to both Claude accounts: run `claude` and `claudette`, and `/login`
     in each (work, then personal).

## Retiring a machine

Delete its keys from both GitHub accounts and from Origin
(`origin ssh-key delete`), remove its login key from the other Mac's
`authorized_keys`, and remove its lines from `allowed_signers`.
