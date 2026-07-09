#!/bin/bash
STATE_FILE="$HOME/.dotfiles/.config/aerospace_sticky_toggle.txt"
stored_window=$(cat "$STATE_FILE" 2>/dev/null | xargs)

if [ -n "$AEROSPACE_FOCUSED_WORKSPACE" ]; then
    [ -n "$stored_window" ] && \
        aerospace move-node-to-workspace --window-id "$stored_window" "$AEROSPACE_FOCUSED_WORKSPACE"
else
    focused_window=$(aerospace list-windows --focused --format '%{window-id}' | xargs)
    if [ "$stored_window" = "$focused_window" ]; then
        > "$STATE_FILE"
    else
        echo "$focused_window" > "$STATE_FILE"
    fi
fi
