#!/bin/sh
# Every app and CLI tool, on both Macs. chezmoi reruns this when it changes.
# brew bundle only installs what's missing; it never removes anything.
# Not on Homebrew (install by hand): Rex, Grok Bot.
set -e
eval "$(/opt/homebrew/bin/brew shellenv sh)"
brew bundle --no-upgrade --file=- <<'BREWFILE'
# Take over apps that were installed by hand instead of failing on them
cask_args adopt: true

tap "nikitabobko/tap"

# Shell and editor
brew "chezmoi"
brew "fzf"
brew "fd"
brew "ripgrep"
brew "mise"
brew "neovim"
brew "tree-sitter-cli" # nvim-treesitter compiles parsers with it
brew "btop"
brew "lazygit"

# Dev
brew "gh"
brew "rust"
brew "poppler"
brew "googleworkspace-cli"
brew "wrangler"
cask "gcloud-cli"
cask "android-platform-tools"
cask "docker-desktop"
cask "datagrip"

# Apps
cask "1password"
cask "1password-cli" # op: chezmoi reads secrets with it
cask "nikitabobko/tap/aerospace"
cask "alcove"
cask "chatgpt"
cask "claude"
cask "discord"
cask "google-chrome"
cask "grok-build-app" # Cursor, renamed Grok Build
cask "linear"
cask "notion"
cask "obsidian"
cask "obs"
cask "droidcam-obs"
cask "paper-design" # Paper, the design tool (not "paper", a wallpaper app)
cask "raycast"
cask "slack"
cask "spotify"
cask "t3-code" # T3 Code (Beta)
cask "tailscale-app"
cask "wispr-flow"
BREWFILE
