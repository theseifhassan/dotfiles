#!/bin/sh
# Tools that ship their own installer and update themselves.
# Each one is installed only if it's missing.
set -e
[ -x "$HOME/.local/bin/claude" ] || curl -fsSL https://claude.ai/install.sh | bash
[ -x "$HOME/.local/bin/origin" ] || curl -fsSL https://downloads.cursor.com/origin/install.sh | sh
[ -x "$HOME/.opencode/bin/opencode" ] || curl -fsSL https://opencode.ai/v2/install | bash
