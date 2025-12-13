#!/bin/bash
STATE_FILE="$HOME/.dotfiles/.config/aerospace_sticky_toggle.txt"

stored_window=$(cat "$STATE_FILE" 2>/dev/null | xargs)
[ -z "$stored_window" ] && exit 0

aerospace move-node-to-workspace --window-id "$stored_window" "$AEROSPACE_FOCUSED_WORKSPACE"
