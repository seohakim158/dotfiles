#!/bin/bash

STATE_FILE="$HOME/.dotfiles/.config/aerospace_sticky_toggle.txt"
FOCUSED_FILE="$HOME/.dotfiles/.config/aerospace_focused_window.txt"

aerospace focus right

if [ -f "$STATE_FILE" ] && [ "$(cat "$STATE_FILE")" = "1" ] && [ -f "$FOCUSED_FILE" ]; then
    sticky_window_id="$(cat "$FOCUSED_FILE")"

    if [ "$focused_window_id" = "$sticky_window_id" ]; then
        aerospace focus right
    fi
fi
