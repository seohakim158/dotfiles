#!/bin/bash
export PATH="/opt/homebrew/bin:$PATH"
# AeroSpace-style layout toggle: press once to enter the mode for the active
# workspace, press again (already in that mode) to flip its direction
# (horizontal <-> vertical) via Rift's global orientation toggle.
target="${1:?usage: layout-mode.sh <stack|bsp|traditional|...>}"

mode=$(rift-cli query workspace-layout 2>/dev/null | jq -r '([.[] | select(.is_active)][0].layout_mode) // empty')

if [ "$mode" = "$target" ]; then
    rift-cli execute layout toggle-orientation >/dev/null 2>&1
else
    rift-cli execute workspace set-layout "$target" >/dev/null 2>&1
fi
