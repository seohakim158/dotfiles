#!/bin/bash
STATE_FILE="$HOME/.config/aerospace/state.txt"

get_sticky_window() {
    sed -n 's/^sticky_window=//p' "$STATE_FILE" 2>/dev/null | head -n 1
}

set_sticky_window() {
    local tmp
    tmp="$(mktemp "$(dirname "$STATE_FILE")/.state.XXXXXX")"
    sed -e "s/^sticky_window=.*/sticky_window=$1/" "$STATE_FILE" > "$tmp" 2>/dev/null || true
    grep -q '^sticky_window=' "$tmp" || echo "sticky_window=$1" >> "$tmp"
    mv "$tmp" "$STATE_FILE"
}

focused_window=$(aerospace list-windows --focused --format '%{window-id}' | xargs)
stored_window=$(get_sticky_window)

if [ "$stored_window" != "$focused_window" ]; then
    set_sticky_window "$focused_window"
else
    [ -n "$stored_window" ] && aerospace move-node-to-workspace --window-id "$stored_window" "$AEROSPACE_FOCUSED_WORKSPACE"
    set_sticky_window ""
fi
