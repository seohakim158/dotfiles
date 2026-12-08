local items <const> = {
    MAC_WINDOWS_TOGGLE = "mac_windows_toggle",
    FRONT_APPS = "front_apps",
    EVENTS = "widgets.events",
    VOLUME = "widgets.volume",
    AIRPODS = "widgets.airpods",
    REMINDERS = "widgets.reminders",
    BRIGHTNESS = "widgets.brightness",
    WIFI = "widgets.wifi",
    BATTERY = "widgets.battery",
    CALENDAR = "widgets.clock",
    WEATHER = "widgets.weather",
    GITHUB = "widgets.github",
}

-- Triggers for the aerospace-backed items (spaces, front apps, windows popup). Both spellings of the
-- workspace event are listened to because the config used both; delete whichever your aerospace.toml
-- does not send.
local aerospace_events <const> = {
    "aerospace_workspace_change",
    "aerospace_workspace_changed",
    "front_app_switched",
    "space_windows_change",
    "update_windows",
}

-- Events sketchybar does not provide itself (sent by aerospace, karabiner, skhd, ...). Registered once at
-- startup so that subscribing to them and triggering them from outside always works.
local custom_events <const> = {
    "aerospace_workspace_change",
    "aerospace_workspace_changed",
    "update_windows",
    "ctrl_down_pressed",
    "ctrl_up_released",
    "arrow_mode_changed",
    "input_source_update",
    "brightness_changed",
    "menu_bar_shown",
    "popup_escape",
    "geek_on",
    "geek_off",
}

return {
    items = items,
    aerospace_events = aerospace_events,
    custom_events = custom_events,
}
