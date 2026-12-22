#!/bin/bash
export PATH="/opt/homebrew/bin:$PATH"
# Toggle "sticky" for the focused window: it follows workspace switches and
# its border turns green while sticky. State lives in $STATE_DIR keyed by the
# window's WindowServer id so a stale marker can never match another window.
set -uo pipefail

STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/rift-sticky"
BORDER_CONFIG="$HOME/.config/riftborders/config.toml"
mkdir -p "$STATE_DIR"

focus=$(rift-cli query windows 2>/dev/null | jq -c '[.[] | select(.is_focused)][0] // empty')
[ -n "$focus" ] || exit 0
wsid=$(jq -r '.window_server_id // empty' <<<"$focus")
pid=$(jq -r '.id.pid' <<<"$focus")
idx=$(jq -r '.id.idx' <<<"$focus")
[ -n "$wsid" ] || exit 0

marker="$STATE_DIR/${wsid}_${pid}_${idx}"
if [ -e "$marker" ]; then
    rm -f "$marker"
    active=$(sed -n 's/^color *= *"\(#[0-9a-fA-F]\{6,8\}\)".*/\1/p' "$BORDER_CONFIG" | head -n1)
    inactive=$(sed -n 's/^inactive_color *= *"\(#[0-9a-fA-F]\{6,8\}\)".*/\1/p' "$BORDER_CONFIG" | head -n1)
    riftborders apply-to="$wsid" \
        color="${active:-#ff5f6d}" inactive_color="${inactive:-#00000000}" \
        >/dev/null 2>&1 || true
else
    : >"$marker"
    riftborders apply-to="$wsid" color="#00ff00" inactive_color="#00ff00" \
        >/dev/null 2>&1 || true
fi
