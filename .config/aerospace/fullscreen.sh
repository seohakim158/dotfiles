#!/bin/bash

case "$(aerospace list-windows --focused --format '%{app-name}')" in
  qutebrowser) qutebrowser :fullscreen ;;
  *) aerospace macos-native-fullscreen ;;
esac
