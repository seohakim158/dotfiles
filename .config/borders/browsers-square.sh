#!/bin/bash
# Applies a square border to every qutebrowser window (via the `borders` tool),
# overriding the global round style from bordersrc for those windows.
# Triggered from AeroSpace: after-startup-command, exec-on-workspace-change,
# and on-window-detected (see ~/.config/aerospace/aerospace.toml).

browser_ids=$(
  /opt/homebrew/bin/aerospace list-windows --all --json | \
  jq -r '.[] | select(.["app-name"] != null and (.["app-name"] | test("qutebrowser"; "i"))) | .["window-id"]'
)

for id in $browser_ids; do
  /opt/homebrew/bin/borders apply-to="$id" style=square width=7.0 order=below
done
