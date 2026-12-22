#!/bin/bash
export PATH="/opt/homebrew/bin:$PATH"
# Nook Caps+j/k (prev/next): Rift port of the old AeroSpace pipeline
#   aerospace list-workspaces --monitor focused --empty no | grep -v -E "<special>" \
#     | aerospace workspace prev|next --stdin
# i.e. move to the previous/next non-empty workspace, excluding index 0
# (the <special> workspace), without wrapping at the ends.
dir="${1:?usage: workspace-step.sh prev|next}"
case "$dir" in (prev|next) ;; (*) echo "usage: $0 prev|next" >&2; exit 2 ;; esac

target=$(rift-cli query workspaces 2>/dev/null | jq -r --arg dir "$dir" '
  (map(select(.window_count > 0 and .index != 0)) | sort_by(.index)) as $ws
  | ((map(select(.is_active)) | .[0].index) // (map(select(.is_focused)) | .[0].index)) as $cur
  | if $cur == null then empty
    elif $dir == "prev" then ($ws | map(select(.index < $cur)) | last.index)
    else ($ws | map(select(.index > $cur)) | first.index)
    end // empty')
[ -n "$target" ] || exit 0
/Users/davidseohakim/.config/rift/sticky-switch.sh "$target"
