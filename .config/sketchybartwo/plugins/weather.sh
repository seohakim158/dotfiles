#!/bin/bash

update_weather() {
    data="$(curl -s "wttr.in/?format=%c%20%t%20%C" | head -n1)"

    icon=$(echo "$data" | awk '{print $1}')
    temp=$(echo "$data" | awk '{print $2}')
    temp="${temp:1}"  # remove leading '+'

    # Everything from the 3rd field onward
    desc=$(echo "$data" | awk '{for (i=3; i<=NF; i++) printf $i " "; print ""}')

    # Trim trailing spaces and %
    desc=$(echo "$desc" | sed 's/%//;s/ *$//')

    sketchybartwo --set weather_icon icon="$icon"
    sketchybartwo --set weather_text icon="$temp" label="$desc"
}

case "$SENDER" in
    "routine") update_weather ;;
    *) update_weather ;;
esac
