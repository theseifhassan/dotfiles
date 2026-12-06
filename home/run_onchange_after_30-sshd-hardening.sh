#!/bin/sh
# Key-only SSH login. sshd lives outside ~, so this installs the drop-in with
# sudo, and only when the file on disk differs.
set -e
dest=/etc/ssh/sshd_config.d/200-hardening.conf
want=$(cat <<'CONF'
# Key-only login. Managed by dotfiles.
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin no
AllowUsers seifhassan
CONF
)
if [ "$(cat "$dest" 2>/dev/null)" = "$want" ]; then
  exit 0
fi
echo "Installing $dest (needs sudo)"
printf '%s\n' "$want" | sudo tee "$dest" >/dev/null
sudo chown root:wheel "$dest"
sudo chmod 644 "$dest"
