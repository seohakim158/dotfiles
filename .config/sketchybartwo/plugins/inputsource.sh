#!/bin/bash

input_source_change() {
    result=$(/opt/homebrew/bin/im-select 2>/dev/null | tr -d '[:space:]')

    icon="A"  # Default to English
    if [[ "$result" == "com.apple.inputmethod.Korean.2SetKorean" ]]; then
      icon="한"
    fi

    sketchybartwo --set inputsource icon="$icon"
}

case "$SENDER" in
  "mouse.scrolled") input_source_change ;;
  *) input_source_change ;;
esac
