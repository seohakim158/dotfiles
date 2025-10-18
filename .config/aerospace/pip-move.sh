#!/bin/bash

STATE_FILE="$HOME/.dotfiles/.config/aerospace_sticky_toggle.txt"
FOCUSED_FILE="$HOME/.dotfiles/.config/aerospace_focused_window.txt"

# Exit if sticky mode is disabled
if [ -f "$STATE_FILE" ] && [ "$(cat "$STATE_FILE")" = "0" ]; then
    exit 0
fi

# ------------------------
# Save currently focused workspace
# ------------------------
current_workspace=$(aerospace list-workspaces --focused)

# ------------------------
# Read sticky window ID from file
# ------------------------
if [ ! -f "$FOCUSED_FILE" ]; then
    exit 0
fi
sticky_window_id=$(cat "$FOCUSED_FILE")

# ------------------------
# Move sticky window to current workspace
# ------------------------
if [ -n "$sticky_window_id" ]; then
    aerospace move-node-to-workspace --window-id "$sticky_window_id" "$current_workspace"
fi
