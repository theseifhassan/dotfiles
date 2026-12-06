export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"
export XDG_CACHE_HOME="$HOME/.cache"

# Redirect tools that don't follow XDG by default
export ANSIBLE_HOME="$XDG_DATA_HOME/ansible"
export NPM_CONFIG_CACHE="$XDG_CACHE_HOME/npm"
export DOLT_ROOT_DIR="$XDG_DATA_HOME/dolt"

# Prevent macOS from creating ~/.zsh_sessions
export SHELL_SESSIONS_DISABLE=1

# Redirects for node and bun
export NODE_REPL_HISTORY="$XDG_STATE_HOME/node/repl_history"
export BUN_INSTALL="$XDG_DATA_HOME/bun"
export BUN_INSTALL_CACHE_DIR="$XDG_CACHE_HOME/bun/install"
