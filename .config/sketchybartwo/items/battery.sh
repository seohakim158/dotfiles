#!/bin/bash

sketchybartwo --add item battery right \
    --set battery script="$PLUGIN_DIR/battery.sh" \
                  update_freq=120 \
                  padding_left=15 \
                  label.drawing=off \
                  popup.align=right \
                  popup.height=80 \
                  click_script="sketchybartwo --set battery popup.drawing=toggle" \
                  --subscribe battery power_source_change system_woke brightness_change

sketchybartwo --add item battery.popup1 popup.battery \
    --set battery.popup1 background.drawing=off \
                         icon.padding_left=15 \
                         icon.padding_right=15 \
                         label.padding_right=15 \
                         label.y_offset=-12 \
                         icon.font="SF Pro:Regular:50.0" \
                         label.font="SF Pro:Regular:12.0"

sketchybartwo --add slider battery.popup2 popup.battery \
    --set battery.popup2 icon.drawing=off label.drawing=off \
                         slider.width=350 \
                         slider.knob="█" \
                         slider.highlight_color=0xff005884 \
                         slider.background.color=0xffffffff \
                         slider.background.height=7 \
                         padding_left=15 \
                         padding_right=15 \
                         click_script='/Users/davidseohakim/.local/bin/lunar set brightness $(sketchybartwo --query battery.popup2 | jq -r .slider.percentage)'

sketchybartwo --add item battery.popup3 popup.battery \
    --set battery.popup3 background.drawing=off \
                         icon.padding_left=15 \
                         icon.padding_right=15 \
                         icon.color=0xff6a93ae
