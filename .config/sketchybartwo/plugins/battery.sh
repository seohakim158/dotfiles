update_battery() {
  bat_info=$(pmset -g batt | grep -E "InternalBattery|Battery")
  percent=$(echo "$bat_info" | grep -Eo "[0-9]+%" | tr -d '%')
  status=$(echo "$bat_info" | awk -F';' '{gsub(/^[ \t]+|[ \t]+$/, "", $3); print tolower($3)}' | sed 's/ present: true//')
  time_remaining=$(echo "$bat_info" | grep -Eo "[0-9]+:[0-9]+ remaining")
  power_source=$(pmset -g batt | head -n1 | awk -F"'" '{print $2}')

  if [[ -z "$time_remaining" ]]; then
      if [[ "$status" == "charging" ]]; then
          time_remaining="Charging"
      elif [[ "$status" == "not charging" ]]; then
          time_remaining="Charging on hold"
      else
          time_remaining="Calculating"
      fi
  else
      hours=$(echo "$time_remaining" | cut -d: -f1)
      mins=$(echo "$time_remaining" | cut -d: -f2 | cut -d' ' -f1)
      mins=$((10#$mins))

      if [[ "$hours" -eq 0 && "$mins" -eq 0 ]]; then
          time_remaining="Fully Charged"
      elif [[ "$status" == "not charging" ]]; then
          time_remaining="Charging on hold"
      else
          time_remaining="${hours} hours ${mins} minutes remaining"
      fi
  fi

  if [[ "$status" == "charging" || "$status" == "charged" || "$status" == "not charging" ]]; then
    if [[ $percent -lt 10 ]]; then icon="󰢟"
    elif [[ $percent -lt 20 ]]; then icon="󰢜"
    elif [[ $percent -lt 30 ]]; then icon="󰂆"
    elif [[ $percent -lt 40 ]]; then icon="󰂈"
    elif [[ $percent -lt 50 ]]; then icon="󰢝"
    elif [[ $percent -lt 60 ]]; then icon="󰂉"
    elif [[ $percent -lt 70 ]]; then icon="󰢞"
    elif [[ $percent -lt 80 ]]; then icon="󰂊"
    elif [[ $percent -lt 90 ]]; then icon="󰂋"
    else icon="󰂅"
    fi
  else
    if [[ $percent -lt 10 ]]; then icon="󰂎"
    elif [[ $percent -lt 20 ]]; then icon="󰁺"
    elif [[ $percent -lt 30 ]]; then icon="󰁼"
    elif [[ $percent -lt 40 ]]; then icon="󰁽"
    elif [[ $percent -lt 50 ]]; then icon="󰁾"
    elif [[ $percent -lt 60 ]]; then icon="󰁿"
    elif [[ $percent -lt 70 ]]; then icon="󰂀"
    elif [[ $percent -lt 80 ]]; then icon="󰂁"
    elif [[ $percent -lt 90 ]]; then icon="󰂂"
    else icon="󰁹"
    fi
  fi

  CURRENT_BRIGHTNESS=$(/Users/davidseohakim/.local/bin/lunar get brightness | tail -n1 | grep -Eo '[0-9]+')

  sketchybartwo --set battery icon="${icon}" label=""
  sketchybartwo --set battery.popup1 icon="${icon}  ${percent}%" label="${time_remaining}"
  sketchybartwo --set battery.popup2 slider.percentage=$CURRENT_BRIGHTNESS
  sketchybartwo --set battery.popup3 icon="Battery Settings" label="" click_script='open "x-apple.systempreferences:com.apple.Battery-Settings.extension"'
}

case "$SENDER" in
    "power_source_change" | "brightness_change")
        update_battery
        ;;
    *)
        update_battery
        ;;
esac
