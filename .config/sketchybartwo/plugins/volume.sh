#!/bin/bash

update_volume() {
  PERCENTAGE=$(osascript -e "output volume of (get volume settings)")
  [[ -z "$PERCENTAGE" ]] && PERCENTAGE=0

  if [[ $PERCENTAGE -eq 0 ]]; then
    ICON="󰝟"
  elif [[ $PERCENTAGE -lt 30 ]]; then
    ICON="󰕿"
  elif [[ $PERCENTAGE -lt 70 ]]; then
    ICON="󰖀"
  else
    ICON="󰕾"
  fi

  sketchybartwo --set volume icon="$ICON"
  sketchybartwo --set volume.slider slider.percentage=$PERCENTAGE
  sketchybartwo --set volume.label label="${PERCENTAGE}"
}

case "$SENDER" in
  "volume_change") update_volume ;;
  *) update_volume ;;
esac
