#!/bin/bash
# Swap between Rift (current) and AeroSpace.
#
#   ~/wm-swap.sh rift       quit AeroSpace, remove its login item, start Rift
#   ~/wm-swap.sh aerospace  stop Rift service, restore AeroSpace login item, launch AeroSpace
#
# Nothing is uninstalled either way. AeroSpace config/scripts stay untouched in
# ~/.config/aerospace; Rift config lives in ~/.config/rift. SketchyBar reads
# whichever WM is running (dual-backend util/aerospace.lua), so no bar changes
# are needed when swapping. Pre-swap snapshot: ~/wm-backup-20261221-104633/
export PATH="/opt/homebrew/bin:$PATH"

case "${1:-}" in
    rift)
        osascript -e 'tell application "AeroSpace" to quit' >/dev/null 2>&1 || true
        sleep 1
        osascript -e 'tell application "System Events" to delete login item "AeroSpace"' >/dev/null 2>&1 || true
        rift service install >/dev/null 2>&1 || true
        rift service start 2>&1 || rift service restart 2>&1
        sleep 2
        rift-cli execute config reload >/dev/null 2>&1 || true
        sketchybar --reload >/dev/null 2>&1 || true
        echo "Rift active (AeroSpace quit, login item removed)."
        ;;
    aerospace)
        rift service stop 2>&1 || true
        sleep 1
        osascript -e 'tell application "System Events" to make login item at end with properties {path:"/Applications/AeroSpace.app", hidden:true}' >/dev/null 2>&1 || true
        open -a AeroSpace
        sleep 2
        sketchybar --reload >/dev/null 2>&1 || true
        echo "AeroSpace active (Rift service stopped; still installed, config kept in ~/.config/rift)."
        ;;
    *)
        echo "Usage: $0 rift|aerospace" >&2
        exit 1
        ;;
esac
