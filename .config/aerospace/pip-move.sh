#!/bin/bash
STATE_FILE="$HOME/.config/aerospace/state.txt"

stored_window=$(sed -n 's/^sticky_window=//p' "$STATE_FILE" 2>/dev/null | head -n 1)
[ -z "$stored_window" ] && exit 0

aerospace move-node-to-workspace --window-id "$stored_window" "$AEROSPACE_FOCUSED_WORKSPACE"
