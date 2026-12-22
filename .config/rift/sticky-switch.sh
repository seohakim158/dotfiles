#!/bin/bash
export PATH="/opt/homebrew/bin:$PATH"
# Workspace switch that carries the sticky window along and focuses it.
#
# usage: sticky-switch.sh <workspace-index|last>
set -uo pipefail

target="${1:?usage: sticky-switch.sh <workspace-index|last>}"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/rift-sticky"
LAST_FILE="$STATE_DIR/last-workspace"
mkdir -p "$STATE_DIR"

active=$(rift-cli query workspaces 2>/dev/null \
    | jq -r '([.[] | select(.is_focused)][0] // [.[] | select(.is_active)][0] | .index) // empty')
last=$(cat "$LAST_FILE" 2>/dev/null || true)
[ -n "$active" ] && printf '%s\n' "$active" >"$LAST_FILE"

# Find a sticky window among the active workspace's windows.
sticky_pid="" sticky_idx=""
while read -r wsid pid idx; do
    [ -n "$wsid" ] || continue
    if [ -e "$STATE_DIR/${wsid}_${pid}_${idx}" ]; then
        sticky_pid="$pid" sticky_idx="$idx"
        break
    fi
done < <(rift-cli query windows 2>/dev/null \
    | jq -r '.[] | "\(.window_server_id // empty) \(.id.pid) \(.id.idx)"')

if [ -n "$sticky_idx" ]; then
    # Alt+<current workspace> means "back and forth" in Rift.
    if [ "$target" = "last" ] || [ "$target" = "$active" ]; then
        target="$last"
    fi
    if [ -n "${target:-}" ] && [ "$target" != "$active" ]; then
        # One command: the move carries the window, and --follow switches to
        # the target workspace and focuses the moved window.
        rift-cli execute workspace move-window "$target" "$sticky_idx" --follow >/dev/null 2>&1 || exit 1
    else
        rift-cli execute window focus --window-id "{\"pid\":$sticky_pid,\"idx\":$sticky_idx}" >/dev/null 2>&1 || true
    fi
    exit 0
fi

if [ "$target" = "last" ]; then
    rift-cli execute workspace last >/dev/null 2>&1
else
    rift-cli execute workspace switch "$target" >/dev/null 2>&1
fi
