#!/bin/bash

sketchybartwo --add item clock right \
    --set clock script="$PLUGIN_DIR/clock.sh" \
                icon.y_offset=7 \
                icon.align=left \
                label.align=right \
                label.y_offset=-7 \
                label.width=auto \
                icon.padding_left=30 \
                padding_left=7 \
                popup.align=right \
                popup.height=70 \
                click_script="sketchybartwo --set clock popup.drawing=toggle" \
                --subscribe clock system_woke

sketchybartwo --add item clock.popup1 popup.clock \
    --set clock.popup1 background.drawing=off \
                         icon.padding_left=15 \
                         icon.padding_right=15 \
                         icon.font="SF Pro:Regular:50.0" \
                         icon.height=100 \
                         label.drawing=off \
                         y_offset=-15

sketchybartwo --add item clock.popup2 popup.clock \
    --set clock.popup2 background.drawing=off \
                         update_freq=1 \
                         icon.padding_left=15 \
                         icon.padding_right=15 \
                         icon.color=0xff99ccff \
                         label="-------------------------------------------------------------------------" \
                         label.y_offset=-30 \
                         label.padding_left=-130

for i in {3..9}; do
    sketchybartwo --add item "clock.popup$i" popup.clock \
                  --set "clock.popup$i" background.drawing=off \
                                         label.padding_left=15 \
                                         label.padding_right=15 \
                                         width=385 \
                                         label.font="SpaceMono Nerd Font:Regular:18.0"
done
