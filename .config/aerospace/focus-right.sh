#!/bin/bash

STATE_FILE="$HOME/.dotfiles/.config/aerospace_sticky_toggle.txt"
FOCUSED_FILE="$HOME/.dotfiles/.config/aerospace_focused_window.txt"

# Focus right first
aerospace focus right

# Get ID + app name of focused window
focused_window_id="$(aerospace list-windows --focused | awk -F "|" '{print $1}' | xargs)"
app_name="$(aerospace list-windows --focused | awk -F "|" '{print $2}' | xargs)"

# If sticky mode is enabled, read the saved window ID
if [ -f "$STATE_FILE" ] && [ "$(cat "$STATE_FILE")" = "1" ] && [ -f "$FOCUSED_FILE" ]; then
    sticky_window_id="$(cat "$FOCUSED_FILE")"

    # If the focused window is the sticky one, skip it and move focus right again
    if [ "$focused_window_id" = "$sticky_window_id" ]; then
        aerospace focus right
        focused_window_id="$(aerospace list-windows --focused | awk -F "|" '{print $1}' | xargs)"
        app_name="$(aerospace list-windows --focused | awk -F "|" '{print $2}' | xargs)"
    fi
fi

# Send updated app name to SketchyBar
sketchybar --trigger front_app_switched INFO="$app_name"
