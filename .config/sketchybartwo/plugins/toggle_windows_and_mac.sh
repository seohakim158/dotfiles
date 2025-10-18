#!/bin/bash

STATE_FILE="$HOME/.config/startup.txt"
AERO_CONF="$HOME/.config/aerospace/aerospace.toml"

echo "0" > "$STATE_FILE"

sed -i "" "s/^outer\.bottom = .*/outer.bottom = 7/" "$AERO_CONF"

aerospace reload-config

sketchybartwo --bar hidden=on

sketchybar --reload
