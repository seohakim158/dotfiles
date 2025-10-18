#!/bin/bash

run() {
  qutebrowser_ids=$(/opt/homebrew/bin/yabai -m query --windows | jq -r '.[] | select(.app == "qutebrowser") | .id')
  for id in $qutebrowser_ids; do
    /opt/homebrew/bin/borders style=square width=7.0 order=below apply-to=$id
  done
}

case "$SENDER" in
  "space_windows_change") run ;;
  *) run ;;
esac
