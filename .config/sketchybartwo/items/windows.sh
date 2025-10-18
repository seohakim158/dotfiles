#!/bin/bash

sketchybartwo --add item windows center \
    --set windows \
    icon.font="sketchybar-app-font:Regular:20.0" \
    icon.color=0xff3399FF \
    icon=":windows_app:" \
    icon.padding_right=15 \
    label.drawing=off \
    click_script='open -a "LaunchNext"'
