#!/bin/bash

sketchybartwo --add item weather_icon left \
    --set weather_icon \
        icon="⛅" \
        label.drawing=off \
        update_freq=1800 \
        script="$PLUGIN_DIR/weather.sh" \
    --subscribe weather_icon routine

sketchybartwo --add item weather_text left \
    --set weather_text \
        icon="--°" \
        icon.y_offset=7 \
        icon.width=auto \
        label="Loading..." \
        label.y_offset=-7 \
        label.padding_right=7 \
        padding_left=7 \
        update_freq=1800 \
        script="$PLUGIN_DIR/weather.sh" \
    --subscribe weather_text routine
