#!/bin/bash

sketchybartwo --remove '/open_app_.*/'
sketchybartwo --remove '/open_ws_.*/'
sketchybartwo --remove '/open_ws_sep_.*/'

sketchybartwo --add item open_apps_subscriber center \
    --set open_apps_subscriber \
          script="$PLUGIN_DIR/apps.sh" \
          drawing=off \
          updates=on

sketchybartwo --subscribe open_apps_subscriber front_app_switched aerospace_workspace_change space_windows_change
