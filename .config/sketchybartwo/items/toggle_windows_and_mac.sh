#!/bin/bash

PLUGIN_DIR="$HOME/.config/sketchybartwo/plugins"

sketchybartwo --add item switch_to_mac right \
    --set switch_to_mac \
        icon="" \
        label.drawing=off \
        click_script="$PLUGIN_DIR/toggle_windows_and_mac.sh"
