#!/bin/bash

reload_bar() {
    sketchybartwo --remove '/open_app_.*/'
    sketchybartwo --remove '/open_ws_sep_.*/'

    focused_window=$(aerospace list-windows --focused --format '%{window-id}')

    workspaces=$(echo "$current_list" | cut -d: -f1 | sort -u)

    first_ws=true
    for ws in $workspaces; do
        if [ "$first_ws" = false ]; then
            sep_name="open_ws_sep_$ws"
            sketchybartwo --add item "$sep_name" center \
                          --set "$sep_name" icon.drawing=off label.drawing=off \
                                        width=30
        fi
        first_ws=false

        ws_windows=$(echo "$current_list" | grep "^$ws:" | sort -t: -k3)
        ws_count=$(echo "$ws_windows" | wc -l)

        while IFS=: read -r workspace id app_name; do
            y_offset=0
            label_text=""
            label_color=0x00000000  # fully transparent (hidden)

            if [ "$id" = "$focused_window" ]; then
                y_offset=3
                label_text="━"
                label_color=0xffffffff
            fi

            if [ "$app_name" = "LaunchNext" ]; then
                continue
            fi

            sketchybartwo --add item open_app_"$id" center \
                --set open_app_"$id" \
                    icon.background.image="app.$app_name" \
                    icon.font="sketchybar-app-font" \
                    icon.background.drawing=on \
                    label="$label_text" \
                    label.color=$label_color \
                    label.y_offset=-17 \
                    label.padding_left=-21 \
                    y_offset=$y_offset \
                    click_script='bash -lc "case \"$BUTTON\" in
                      right) aerospace close --window-id '"$id"' ;;
                      *) aerospace focus --window-id '"$id"' ;;
                    esac"'
        done <<< "$ws_windows"
    done
}

windows=$(aerospace list-windows --all --format "id=%{window-id},workspace=%{workspace},app=%{app-name}")

current_list=$(echo "$windows" | while IFS= read -r line; do
    id=$(echo "$line" | sed -n 's/.*id=\([^,]*\).*/\1/p')
    ws=$(echo "$line" | sed -n 's/.*workspace=\([^,]*\),.*/\1/p')
    app=$(echo "$line" | sed -n 's/.*app=\(.*\)$/\1/p')

    [ -z "$id" ] && continue
    [ -z "$app" ] && continue

    echo "$ws:$id:$app"
done | sort)

# Apps live in the [apps] section of sketchybar's shared state file; keep other sections intact.
state_file="$HOME/.config/sketchybar/state.txt"
prev_list=$(awk '/^\[[a-z]+\]$/{section=$0; next} section=="[apps]"{print}' "$state_file" 2>/dev/null)

if [ "$current_list" != "$prev_list" ]; then
    tmp="$(mktemp "$(dirname "$state_file")/.state.XXXXXX")"
    awk '/^\[[a-z]+\]$/{skip=($0=="[apps]"); if(!skip) print; next} !skip{print}' "$state_file" > "$tmp" 2>/dev/null || true
    [ -s "$tmp" ] && [ "$(tail -n 1 "$tmp")" != "" ] && echo "" >> "$tmp"
    echo "[apps]" >> "$tmp"
    echo "$current_list" >> "$tmp"
    mv "$tmp" "$state_file"
    reload_bar
else
    focused_window=$(aerospace list-windows --focused --format '%{window-id}')

    total_apps=$(echo "$current_list" | wc -l)

    while IFS=: read -r ws id app_name; do
        y_offset=0
        label_text=""
        label_color=0x00000000

        if [ "$id" = "$focused_window" ]; then
            y_offset=3
            label_text="━"
            label_color=0xffffffff
        fi

        sketchybartwo --set open_app_"$id" \
            icon.background.image="app.$app_name" \
            y_offset=$y_offset \
            label="$label_text" \
            label.color=$label_color \
            2>/dev/null
    done <<< "$current_list"
fi

case "$SENDER" in
    "aerospace_workspace_change"|"front_app_switched"|"system_woke"|"space_windows_change" | "")
        ;;
    *)
        reload_bar
        ;;
esac
