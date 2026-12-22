#!/bin/bash
# Switches the SketchyBar event source between Rift CLI subscriptions and the
# AeroSpace fallback.
#
#   event_source.sh            toggle
#   event_source.sh rift       register Rift CLI subscriptions (subscribe.sh)
#   event_source.sh aerospace  remove them, rely on AeroSpace events/polling
#   event_source.sh status     print the current source
#
# State: ~/.config/sketchybar/.event_source (rift|aerospace)
export PATH="/opt/homebrew/bin:$PATH"

STATE="$HOME/.config/sketchybar/.event_source"
RIFT_SUBSCRIBE="$HOME/.config/rift/subscribe.sh"
EVENTS="workspace_changed windows_changed focused_window_changed window_title_changed"

current=$(cat "$STATE" 2>/dev/null)
[ "$current" = "aerospace" ] || current="rift"

case "${1:-toggle}" in
    rift|aerospace) next="$1" ;;
    toggle)
        if [ "$current" = "rift" ]; then next="aerospace"; else next="rift"; fi
        ;;
    status)
        echo "$current"
        exit 0
        ;;
    *)
        echo "usage: $0 [toggle|rift|aerospace|status]" >&2
        exit 2
        ;;
esac

# Write first: subscribe.sh reads this file and refuses to register when off.
printf '%s\n' "$next" > "$STATE"

if [ "$next" = "rift" ]; then
    "$RIFT_SUBSCRIBE" >/dev/null 2>&1 || true
else
    for event in $EVENTS; do
        rift-cli subscribe unsub-cli "$event" >/dev/null 2>&1 || true
    done
fi

sketchybar --trigger event_source_changed >/dev/null 2>&1 || true
