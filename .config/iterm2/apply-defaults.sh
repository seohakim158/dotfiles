#!/bin/sh
# apply-defaults.sh - make the "Ghostty" dynamic profile iTerm2's default
# profile and match Ghostty's quit-after-last-window behavior.
#
# The visual settings live in DynamicProfiles/ghostty.json (linked into
# ~/Library/Application Support/iTerm2/DynamicProfiles by install.sh). This
# script only sets the two preferences that must point at it.
#
# Run with iTerm2 QUIT: iTerm2 rewrites its preferences on exit.
set -eu

here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
guid=$(/usr/bin/python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["Profiles"][0]["Guid"])' \
    "$here/DynamicProfiles/ghostty.json")

if pgrep -x iTerm2 >/dev/null 2>&1; then
    echo "iTerm2 is running; quit it first, then re-run $0" >&2
    exit 1
fi

defaults write com.googlecode.iterm2 "Default Bookmark Guid" -string "$guid"
defaults write com.googlecode.iterm2 "QuitWhenAllWindowsClosed" -bool true
echo "iTerm2 default profile -> Ghostty ($guid)"
