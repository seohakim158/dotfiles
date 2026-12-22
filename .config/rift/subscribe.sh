#!/bin/bash
export PATH="/opt/homebrew/bin:$PATH"
# Registers Rift event subscriptions (run via [settings] run_on_start).
# Event names sent to SketchyBar are intentionally unchanged
# (aerospace_workspace_change / front_app_switched) so the existing
# SketchyBar config works under both AeroSpace and Rift.
RIFT_DIR="$HOME/.config/rift"

# Respect the SketchyBar event-source toggle: when it is set to the AeroSpace
# fallback, leave Rift CLI subscriptions off (see ~/.config/sketchybar/helpers/event_source.sh).
if [ "$(cat "$HOME/.config/sketchybar/.event_source" 2>/dev/null)" = "aerospace" ]; then
    exit 0
fi

# Replace any previous registrations so re-running this is idempotent.
for ev in workspace_changed windows_changed focused_window_changed window_title_changed stacks_changed layout_changed; do
    rift-cli subscribe unsub-cli "$ev" >/dev/null 2>&1 || true
done

# AeroSpace exec-on-workspace-change was:
#   sketchybar --trigger aerospace_workspace_change; browsers-square.sh
rift-cli subscribe cli --event workspace_changed --command sh --args -c \
    --args "sketchybar --trigger aerospace_workspace_change; $RIFT_DIR/browsers-square.sh" >/dev/null 2>&1

rift-cli subscribe cli --event windows_changed --command sh --args -c \
    --args "sketchybar --trigger aerospace_workspace_change; $RIFT_DIR/browsers-square.sh" >/dev/null 2>&1

# AeroSpace on-focus-changed was:
#   sketchybar --trigger front_app_switched
rift-cli subscribe cli --event focused_window_changed --command sh --args -c \
    --args "sketchybar --trigger front_app_switched" >/dev/null 2>&1

rift-cli subscribe cli --event window_title_changed --command sh --args -c \
    --args "sketchybar --trigger aerospace_workspace_change" >/dev/null 2>&1

# Joining / stacking windows (consume, join, toggle_stack, unjoin) only mutates
# the layout tree: no window is added or removed and focus may not move, so the
# events above never fire. Forward the layout events too so the pill row and
# workspace items rebuild their container structure.
for ev in stacks_changed layout_changed; do
    rift-cli subscribe cli --event "$ev" --command sh --args -c \
        --args "sketchybar --trigger aerospace_workspace_change" >/dev/null 2>&1
done

# Mirror AeroSpace after-startup-command (borders for browser windows).
"$RIFT_DIR/browsers-square.sh" >/dev/null 2>&1 || true
sketchybar --trigger aerospace_workspace_change >/dev/null 2>&1 || true
