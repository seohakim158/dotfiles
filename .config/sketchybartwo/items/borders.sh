#!/bin/bash

sketchybartwo --add item borders left \
           --set borders script="$PLUGIN_DIR/borders.sh" \
           --subscribe borders space_windows_change
