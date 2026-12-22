#!/bin/bash
export PATH="/opt/homebrew/bin:$PATH"
# Rift port of the AeroSpace alt-shift-slash binding:
# close every window on the "" workspace (index 0 here).
# Note: rift-cli query workspaces covers the current macOS Space's workspaces.
for id in $(rift-cli query workspaces 2>/dev/null | jq -r '.[] | select(.index == 0) | .windows[]? | .window_server_id'); do
    rift-cli execute window close --window-server-id "$id" >/dev/null 2>&1
done
