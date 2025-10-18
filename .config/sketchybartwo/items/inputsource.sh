#!/bin/bash

sketchybartwo --add item inputsource right \
           --set inputsource \
                icon="A" \
                label.drawing=off \
                padding_left=15 \
                script="$PLUGIN_DIR/inputsource.sh" \
           --subscribe inputsource mouse.scrolled
