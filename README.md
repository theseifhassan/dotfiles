# Dotfiles

Ansible-based macOS dotfiles.

Two machines, one profile each — both full development environments:

- **Personal** — the Mac mini (`macmini`). Also the Ansible controller: it
  provisions itself over the local connection and pushes to the MacBook over
  Tailscale SSH.
- **Work** — the MacBook (`macbook`). Provisioned by push from the mini; no
  personal credential ever lands on it.

Both machines run the same `site.yml` role list. Profile differences (git
identity, tokens, app picks) live in `group_vars/personal/` and
`group_vars/work/`; the inventory decides which machine is which. Both join
the tailnet, and either can SSH to the other from anywhere: the tailnet is
the encrypted network, auth is sshd + the peer profile's key. Tailscale SSH
is deliberately OFF — its macOS server is broken upstream
(tailscale/tailscale#18957), and with the pref on, tailscaled claims tailnet
port 22 and blackholes it. Re-enable via `tailscale_ssh` once fixed.

## Quick Start

All commands run from the mini (the controller):

```bash
# First-time controller setup (installs toolchain, provisions this machine)
./bootstrap.sh

# Re-run for this machine / the MacBook / both
ansible-playbook site.yml --limit personal --ask-vault-pass
ansible-playbook site.yml --limit work --ask-vault-pass
ansible-playbook site.yml --ask-vault-pass

# Single role
ansible-playbook site.yml -t claude --ask-vault-pass
```

### Provisioning a fresh MacBook

1. Make it reachable over SSH: enable Remote Login (System Settings → General
   → Sharing) on the LAN, or join it to the tailnet with Tailscale SSH.
2. Prepare it from the mini (installs Xcode CLT + Homebrew over SSH):

   ```bash
   ./bootstrap-target.sh macbook
   ```

3. Add the work-profile vault keys if not present (see Secrets below), then:

   ```bash
   ansible-playbook site.yml --limit work --ask-vault-pass
   ```

The roles that touch system settings need sudo; `ansible_become_password` is
wired per profile from the vault, so `--ask-vault-pass` alone is enough (no
separate `--ask-become-pass`).

## Shell, editor and Rex (chezmoi)

zsh, Neovim and Rex config live in `home/`, managed by
[chezmoi](https://chezmoi.io) rather than Ansible (`.chezmoiroot` points
chezmoi at `home/`). Per-machine differences are templates switched on
hostname (`home/private_dot_config/private_zsh/private_conf.d/local.zsh.tmpl`,
`dot_zprofile.tmpl`). The packages these configs need are in
`home/run_onchange_before_10-brew.sh`; fzf-tab comes from
`home/.chezmoiexternal.toml`.

```bash
chezmoi diff     # what would change in ~
chezmoi apply    # write it
chezmoi re-add   # pull edits made in ~ back into home/
```

One-time setup on a machine with this checkout at `~/Projects/dotfiles`:

```bash
brew install chezmoi
mkdir -p ~/.config/chezmoi
echo 'sourceDir = "~/Projects/dotfiles"' > ~/.config/chezmoi/chezmoi.toml
chezmoi diff && chezmoi apply
```

## Roles

| Role | What it does |
|------|-------------|
| ssh | The machine's GitHub key (`~/.ssh/id_ed25519_github`, material per profile from the vault); SSH config with the peer machine pinned to its tailnet IP; authorizes the peer profile's key and ensures Remote Login — no machine keys |
| git | Git config with the machine's single profile identity; GitHub CLI + Graphite CLI |
| mise | Per-project tool/env management; renders profile secrets |
| ghostty | Terminal emulator |
| tmux | Terminal multiplexer + tmux-sessionizer |
| claude | Claude Code (the machine's profile account) |
| zed | Zed editor |
| apps | Per-app installs — GUI casks (Chrome, Notion, Slack, Figma, Linear, Discord, DataGrip, 1Password), official-DMG apps (Gather, Wispr Flow, Raycast Beta, Alcove; shared install routine), and dev CLIs (Lazygit, ripgrep, gcloud, gws); each task tagged, so `-t slack` targets one and `-t apps` runs all. Slack + Gather work-only, Discord personal-only |
| obs | OBS Studio with DroidCam plugin (personal only) |
| fonts | Berkeley Mono from a private personal repo — cloned on the controller, pushed to targets |
| tailscale | Headless `tailscaled` system daemon; joins the tailnet with Tailscale SSH on every machine |
| colima | Docker runtime via Colima |

Foundation roles (`xdg`, `homebrew`) are pulled in automatically via role dependencies.

App split: shared on both — Chrome, Notion, Figma, Linear, DataGrip, Raycast
Beta, Wispr Flow, Alcove, 1Password, Zed. Work-only — Slack, Gather.
Personal-only — Discord, OBS.

## Shell Keybindings

| Keybinding | Context | Action |
|------------|---------|--------|
| `Ctrl-r` | Shell | fzf-powered reverse history search |
| `**<TAB>` | Shell | fzf file/path completion trigger |
| `<TAB>` | Shell | fzf-tab fuzzy completion (replaces default menu) |
| `Ctrl-f` | Shell | Launch tmux-sessionizer |
| `<prefix> f` | tmux | Launch tmux-sessionizer |

## tmux-sessionizer

Based on [ThePrimeagen's script](https://github.com/ThePrimeagen/.dotfiles). Searches `~/Desktop` for project directories and `~/Desktop/worktrees/{project}` for individual worktree checkouts (the `search_paths` array in the script), then creates or switches to a named tmux session rooted at the selected directory. Worktree sessions are named `{project}/{worktree}`; everything else uses the bare directory name.

The script is deployed to `~/.local/bin/tmux-sessionizer` and can also be called directly with a path argument:

```bash
tmux-sessionizer ~/Desktop/my-app
```

## mise env

[mise](https://mise.jdx.dev) is the single global owner of env vars, secrets,
and tool versions. The global config (`~/.config/mise/config.toml`, rendered
per profile by the `mise` role, mode 0600) carries everything in one place:
`[env]` (EDITOR/VISUAL, `CLAUDE_CONFIG_DIR`, `FZF_DEFAULT_OPTS`,
`SAW_WORKTREE_ROOT`, and the profile secrets like `GH_TOKEN` inline from the
vault) and `[tools]` (node, pnpm, bun). Rotating a secret means editing the
vault and re-running the playbook.

The only env vars set outside mise are the bootstrap ones mise itself depends
on: the XDG paths and `ZDOTDIR`, exported from `~/.zshenv` before mise
activates. Everything else — including new API keys — goes in the mise
config, never in zsh files.

General CLIs (`gh`, `gt`, `lazygit`) are installed globally via Homebrew (the
`git` and `apps` roles), so they're deliberately not managed by mise.

## Secrets

Secrets are encrypted in the repo via Ansible Vault (`group_vars/all/vault.yml`)
and rendered at playbook time into the machine's mise config
(`~/.config/mise/config.toml`, mode 0600). Nothing plaintext is ever
committed. The vault holds both profiles' secrets; each machine only ever
receives its own profile's.

Keys the vault must hold (add with `ansible-vault edit group_vars/all/vault.yml`):

| Key | Used by |
|-----|---------|
| `vault_sudo_password.personal` / `.work` | become password per machine |
| `vault_gh_token.personal` / `.work` | mise config `[env]` per profile |
| `vault_graphite_token.personal` / `.work` | Graphite user config per profile |
| `vault_ssh_key.personal` / `.work` | the profile SSH keypair per machine |
| `vault_tailscale_authkey` | optional non-interactive `tailscale up` |
