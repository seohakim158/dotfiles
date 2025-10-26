#!/bin/bash

STATE_FILE="$HOME/.dotfiles/.config/aerospace_sticky_toggle.txt"
FOCUSED_FILE="$HOME/.dotfiles/.config/aerospace_focused_window.txt"

focused_window=$(aerospace list-windows --focused | awk -F '|' '{print $1}' | xargs)

if [ -f "$STATE_FILE" ] && [ "$(cat "$STATE_FILE")" = "0" ]; then
    echo "1" > "$STATE_FILE"

    if [ -n "$focused_window" ]; then
        echo "$focused_window" > "$FOCUSED_FILE"
    fi
else
    echo "0" > "$STATE_FILE"
fi
