#!/bin/bash

run() {
  qutebrowser_ids=$(
    /opt/homebrew/bin/aerospace list-windows --all --json | \
    jq -r '.[] | select(.["app-name"] != null and (.["app-name"] | test("qutebrowser"; "i"))) | .["window-id"]'
  )

  for id in $qutebrowser_ids; do
    /opt/homebrew/bin/borders apply-to="$id" style=square width=7.0 order=below
  done
}

case "$SENDER" in
  "space_windows_change") run ;;
  *) run ;;
esac
