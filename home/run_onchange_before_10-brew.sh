#!/bin/sh
# Packages the managed configs need. chezmoi reruns this only when it changes.
set -e
eval "$(/opt/homebrew/bin/brew shellenv sh)"
brew bundle --no-upgrade --file=- <<'BREWFILE'
brew "chezmoi"
brew "fzf"
brew "mise"
brew "neovim"
brew "tree-sitter-cli" # nvim-treesitter compiles parsers with it
brew "ripgrep"         # telescope live_grep
brew "fd"              # telescope find_files
BREWFILE
