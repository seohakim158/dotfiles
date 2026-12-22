#!/bin/bash
export PATH="/opt/homebrew/bin:$PATH"
# Workspace prev/next: resolve the target like Rift's next/prev (non-empty
# workspaces, wrapping) and let sticky-switch carry and focus a sticky window.
set -uo pipefail

dir="${1:-next}"
case "$dir" in (prev|next) ;; (*) echo "usage: $0 prev|next" >&2; exit 2 ;; esac

target=$(rift-cli query workspaces 2>/dev/null | jq -r --arg dir "$dir" '
    (map(select(.window_count > 0)) | sort_by(.index)) as $ws
    | (map(select(.is_active))[0].index) as $cur
    | if ($ws | length) == 0 then empty
      elif $dir == "prev" then
        (($ws | map(select(.index < $cur)) | last.index) // ($ws | last.index))
      else
        (($ws | map(select(.index > $cur)) | first.index) // ($ws[0].index))
      end')
[ -n "$target" ] || exit 0
/Users/davidseohakim/.config/rift/sticky-switch.sh "$target"
