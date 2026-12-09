#!/bin/sh
# vim-tmux-navigator for the herdr TUI, bound to ctrl-hjkl in config.toml.
# Forwards the key when (n)vim is in front, so nvim moves between its own
# splits and calls `herdr pane focus` at the edge (nvim-nelson keymaps.lua).
# Otherwise it moves herdr's focus.
# Usage: vim-nav.sh left|down|up|right
set -eu

case "$1" in
  left) key=ctrl+h ;;
  down) key=ctrl+j ;;
  up) key=ctrl+k ;;
  right) key=ctrl+l ;;
  *) exit 2 ;;
esac

pane=${HERDR_ACTIVE_PANE_ID:?}
herdr=${HERDR_BIN_PATH:-herdr}

if "$herdr" pane process-info --pane "$pane" |
  grep -Eq '"name":"(n?vim?|vimdiff|nvim-[^"]*)"'; then
  exec "$herdr" pane send-keys "$pane" "$key" >/dev/null
fi
exec "$herdr" pane focus --pane "$pane" --direction "$1" >/dev/null
