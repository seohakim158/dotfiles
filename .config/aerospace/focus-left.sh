#!/bin/bash

STATE_FILE="$HOME/.dotfiles/.config/aerospace_sticky_toggle.txt"
FOCUSED_FILE="$HOME/.dotfiles/.config/aerospace_focused_window.txt"
FULLSCREEN_FILE="$HOME/.dotfiles/.config/mac_fullscreen_state.txt"

if [ -f "$FULLSCREEN_FILE" ] && grep -q "true" "$FULLSCREEN_FILE"; then
    exit 0
fi

aerospace focus --ignore-floating left

if [ -f "$STATE_FILE" ] && [ "$(cat "$STATE_FILE")" = "1" ] && [ -f "$FOCUSED_FILE" ]; then
    sticky_window_id="$(cat "$FOCUSED_FILE")"

    if [ "$focused_window_id" = "$sticky_window_id" ]; then
        aerospace focus --ignore-floating left
    fi
fi

# #!/bin/bash

# STATE_FILE="$HOME/.dotfiles/.config/aerospace_sticky_toggle.txt"
# FOCUSED_FILE="$HOME/.dotfiles/.config/aerospace_focused_window.txt"

# # Focus left first
# aerospace focus left

# # Get ID + app name of focused window
# focused_window_id="$(aerospace list-windows --focused | awk -F "|" '{print $1}' | xargs)"
# app_name="$(aerospace list-windows --focused | awk -F "|" '{print $2}' | xargs)"

# # If sticky mode is enabled, read the saved window ID
# if [ -f "$STATE_FILE" ] && [ "$(cat "$STATE_FILE")" = "1" ] && [ -f "$FOCUSED_FILE" ]; then
#     sticky_window_id="$(cat "$FOCUSED_FILE")"

#     # If the focused window is the sticky one, skip it and move focus left again
#     if [ "$focused_window_id" = "$sticky_window_id" ]; then
#         aerospace focus left
#         focused_window_id="$(aerospace list-windows --focused | awk -F "|" '{print $1}' | xargs)"
#         app_name="$(aerospace list-windows --focused | awk -F "|" '{print $2}' | xargs)"
#     fi
# fi

# # Send updated app name to SketchyBar
# sketchybar --trigger front_app_switched INFO="$app_name"
