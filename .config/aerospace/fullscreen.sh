#!/bin/bash

APP_NAME=$(aerospace list-windows --focused --format '%{app-name}')

if [ "$APP_NAME" = "qutebrowser" ]; then
    qutebrowser :fullscreen
else
    aerospace macos-native-fullscreen
fi
