#!/bin/bash

sketchybartwo --add item volume right \
    --set volume script="$PLUGIN_DIR/volume.sh" \
                 padding_left=15 \
                 label.drawing=off \
                 popup.align=right \
                 popup.height=40 \
                 popup.horizontal=on \
                 click_script="sketchybartwo --set volume popup.drawing=toggle" \
    --subscribe volume volume_change

sketchybartwo --add slider volume.slider popup.volume \
    --set volume.slider icon.drawing=off label.drawing=off \
                       slider.width=200 \
                       slider.knob="█" \
                       slider.highlight_color=0xff005884 \
                       slider.background.color=0xffffffff \
                       slider.background.height=7 \
                       padding_left=15 \
                       click_script='
                                    PERCENTAGE=$(sketchybartwo --query volume.slider | jq -r .slider.percentage)
                                    osascript -e "set volume output volume $PERCENTAGE"
                                    sketchybartwo --set volume.label label="${PERCENTAGE}"
                                    '

sketchybartwo --add item volume.label popup.volume \
    --set volume.label background.drawing=off \
                       label.font="SF Pro:Regular:17.0" \
                       label.padding_right=15 \
                       padding_left=7 \
                       padding_right=-5 \
                       label.color=0xffffffff
