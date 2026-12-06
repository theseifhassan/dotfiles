# Two Claude accounts: `claude` is work (~/.claude), `claudette` is personal
# (~/.claudette, which links to ~/.claude for everything but the login).
# Switching also restarts opencode's background service on that account, so
# its Claude Agent connection follows. `claudette -c` continues the last
# conversation on the other account.
_claude_as() {
  local account=$1; shift
  local state=$XDG_STATE_HOME/claude-account
  local -a vars=(-u CLAUDE_CONFIG_DIR) # work: Claude Code's default folder
  [[ $account == personal ]] && vars=(CLAUDE_CONFIG_DIR=$HOME/.claudette)
  if [[ $(cat $state 2>/dev/null) != $account ]]; then
    mkdir -p ${state:h}
    print -r -- $account >| $state
    env $vars opencode service restart >/dev/null && print "opencode → $account"
  fi
  env $vars claude "$@"
}
claude() { _claude_as work "$@" }
claudette() { _claude_as personal "$@" }
