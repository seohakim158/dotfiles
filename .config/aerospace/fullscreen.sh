#!/bin/bash

FULLSCREEN_FILE="$HOME/.dotfiles/.config/mac_fullscreen_state.txt"
LOCK_FILE="/tmp/aerospace_focus_lock"

if [ -f "$LOCK_FILE" ]; then
    exit 0
fi

if [ -f "$FULLSCREEN_FILE" ] && grep -q "true" "$FULLSCREEN_FILE"; then
    touch "$LOCK_FILE"
    aerospace focus-back-and-forth
    sleep 0.2
    rm -f "$LOCK_FILE"
fi
