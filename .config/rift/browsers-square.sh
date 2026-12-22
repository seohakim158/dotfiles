#!/bin/bash
export PATH="/opt/homebrew/bin:$PATH"
# Applies a square border to every qutebrowser window via riftborders'
# per-window style override, at the same width as the global round border.
# Triggered from Rift subscriptions (see subscribe.sh): workspace_changed and
# windows_changed, mirroring the old AeroSpace startup/workspace-change hooks.
RB=/opt/homebrew/opt/riftborders/bin/riftborders
# same thickness as the global round border
WIDTH=$(sed -n 's/^width *= *//p' "$HOME/.config/riftborders/config.toml" | head -n 1)
WIDTH=${WIDTH:-3}

browser_ids=$(
  rift-cli query windows 2>/dev/null | \
  jq -r '.[] | select(.app_name != null and (.app_name | test("qutebrowser"; "i"))) | .window_server_id'
)

for id in $browser_ids; do
  "$RB" apply-to="$id" style=square width="$WIDTH" >/dev/null 2>&1
done
