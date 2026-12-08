#!/bin/bash

STATE_FILE="$HOME/.config/sketchybar/state.txt"
AERO_CONF="$HOME/.config/aerospace/aerospace.toml"

# Set mode=0 in the [bar] section, preserving theme and all other sections.
tmp="$(mktemp "$(dirname "$STATE_FILE")/.state.XXXXXX")"
sed -e 's/^mode=.*/mode=0/' "$STATE_FILE" > "$tmp" 2>/dev/null || true
grep -q '^mode=' "$tmp" || { echo "[bar]" >> "$tmp"; echo "mode=0" >> "$tmp"; }
mv "$tmp" "$STATE_FILE"

sed -i "" "s/^outer\.bottom = .*/outer.bottom = 7/" "$AERO_CONF"

aerospace reload-config

sketchybartwo --bar hidden=on

sketchybar --reload
