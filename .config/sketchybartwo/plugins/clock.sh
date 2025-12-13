#!/bin/bash

pgrep -f 'plugins/clock' >/dev/null || ~/.config/sketchybartwo/plugins/clock &

sketchybartwo --set "clock.popup2" icon="$(date +"%d %B %Y")"

CAL_ROWS=()
line_index=0
while IFS= read -r line; do
    if [ $line_index -eq 0 ]; then
        formatted_line=$(echo "$line" | awk '{for(i=1;i<=NF;i++){printf "%s", $i; if(i<NF) printf "  "} print ""}')
    else
        leading_spaces=$(echo "$line" | grep -o '^[ ]*')
        trimmed_line=$(echo "$line" | sed 's/^[ ]*//')
        formatted_numbers=$(echo "$trimmed_line" | awk '{
            for(i=1;i<=NF;i++){
                if(i==1) {
                    printf "%s", $i
                } else {
                    printf " %2s", $i
                }
                if(i<NF) printf "  "
            }
            print ""
        }')
        formatted_line="${leading_spaces}${formatted_numbers}"
        if [ $line_index -eq 2 ]; then
            formatted_line="            $formatted_line" # Hardcode for now
        fi
    fi
    CAL_ROWS+=("$formatted_line")
    ((line_index++))
done < <(cal)

index=0
for row in "${CAL_ROWS[@]}"; do
    item_index=$((index + 3))
    [[ -n "$row" ]] && sketchybartwo --set "clock.popup$item_index" label="$row" drawing=on
    ((index++))
done

while [ $index -le 6 ]; do
    item_index=$((index + 3))
    sketchybartwo --set "clock.popup$item_index" label="" drawing=off
    ((index++))
done
