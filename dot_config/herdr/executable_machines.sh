#!/bin/sh
# Roverspace picker for the herdr TUI (cmd+shift+m popup in config.toml).
# enter opens a tab that ssh-es into the workspace, resuming it if stopped;
# ctrl-w only wakes it, in the background, and a herdr toast says when it's up.
set -eu

herdr=${HERDR_BIN_PATH:-herdr}

if ! list=$(roverspace --no-input workspaces 2>&1); then
  printf '%s\n\nPress any key to close.' "$list"
  read -r _
  exit 1
fi

out=$(printf '%s\n' "$list" | fzf --reverse --no-multi --expect=ctrl-w \
  --header 'enter: ssh in a new tab   ctrl-w: wake only') || exit 0
key=$(printf '%s\n' "$out" | sed -n 1p)
ws=$(printf '%s\n' "$out" | sed -n 2p | awk '{print $1}')
[ -n "$ws" ] || exit 0

if [ "$key" = ctrl-w ]; then
  nohup sh -c '
    if roverspace ssh "$1" --start --no-input -- true >/dev/null 2>&1; then
      "$2" notification show "$1 is awake" --sound done
    else
      "$2" notification show "$1 failed to wake" --sound request
    fi' sh "$ws" "$herdr" >/dev/null 2>&1 &
  exit 0
fi

pane=$("$herdr" tab create --workspace "${HERDR_ACTIVE_WORKSPACE_ID:?}" --label "$ws" --focus |
  python3 -c 'import json, sys; print(json.load(sys.stdin)["result"]["root_pane"]["pane_id"])')
"$herdr" pane run "$pane" "roverspace ssh $ws --start" >/dev/null
