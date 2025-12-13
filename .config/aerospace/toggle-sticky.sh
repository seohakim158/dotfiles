#!/bin/bash
STATE_FILE="$HOME/.dotfiles/.config/aerospace_sticky_toggle.txt"

focused_window=$(aerospace list-windows --focused --format '%{window-id}' | xargs)
stored_window=$(cat "$STATE_FILE" 2>/dev/null | xargs)

if [ "$stored_window" != "$focused_window" ]; then
    echo "$focused_window" > "$STATE_FILE"
else
    [ -n "$stored_window" ] && aerospace move-node-to-workspace --window-id "$stored_window" "$AEROSPACE_FOCUSED_WORKSPACE"
    > "$STATE_FILE"
fi
