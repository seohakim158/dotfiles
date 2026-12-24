local items <const> = {
    FRONT_APPS = "front_apps",
    EVENTS = "widgets.events",
    VOLUME = "widgets.volume",
    WIFI = "widgets.wifi",
    BATTERY = "widgets.battery",
    CALENDAR = "widgets.clock",
    INPUT_SOURCE = "widgets.input_source",
    EVENT_SOURCE = "widgets.event_source",
}

-- Seconds between refreshes of the background providers.
local refresh <const> = {
    stats = 1.0,
    battery = 120,
    events = 300,
    events_ttl = 60, -- how long a fetched event count stays valid
    disk = 300,
    input_source = 1, -- seconds between input source polls (SketchyBar has no input-source event)
}

-- Interface used by the network stats and the wifi details.
local network_interface <const> = "en0"

-- Strftime formats for the clock.
local clock_format <const> = {
    date = "%y.%m.%d",
    time = "%H.%M.%S",
}

-- Triggers for the aerospace-backed items (spaces, front apps, windows popup).
local aerospace_events <const> = {
    "aerospace_workspace_change",
    "front_app_switched",
    "space_windows_change",
}

-- Events sketchybar does not provide itself (sent by aerospace, karabiner, skhd, ...). Registered once at
-- startup so that subscribing to them and triggering them from outside always works.
local custom_events <const> = {
    "aerospace_workspace_change",
    "arrow_mode_changed",
    "event_source_changed",
    "ctrl_down_pressed",
    "ctrl_up_released",
    "menu_bar_shown",
    "popup_escape",
    "modifier_changed",
    "caps_down",
    "caps_up",
}

return {
    items = items,
    refresh = refresh,
    network_interface = network_interface,
    clock_format = clock_format,
    aerospace_events = aerospace_events,
    custom_events = custom_events,
}
