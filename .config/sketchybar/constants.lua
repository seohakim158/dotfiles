local events <const> = {
    AEROSPACE_WORKSPACE_CHANGED = "aerospace_workspace_changed",
    AEROSPACE_SWITCH = "aerospace_switch",
    SWAP_MENU_AND_SPACES = "swap_menu_and_spaces",
    SWAP_MAC_AND_WINDOWS = "swap_mac_and_windows",
    FRONT_APP_SWITCHED = "front_app_switched",
    UPDATE_WINDOWS = "update_windows",
    SEND_MESSAGE = "send_message",
    HIDE_MESSAGE = "hide_message",
}

local items <const> = {
    SPACES = "workspaces",
    MENU = "menu",
    MENU_TOGGLE = "menu_toggle",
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
    KAKAOTALK = "widgets.kakaotalk",
    GITHUB = "widgets.github",
}

local aerospace <const> = {
    LIST_ALL_WORKSPACES = "aerospace list-workspaces --monitor focused | grep -v -E '􀎡'",
    GET_CURRENT_WORKSPACE = "aerospace list-workspaces --focused",
    LIST_WINDOWS =
    "aerospace list-windows --workspace focused --format \"id=%{window-id}, app=%{app-name}, name=%{window-title}\"",
    LIST_EVERY_WINDOW = "aerospace list-windows --monitor focused --format \"workspace=%{workspace}, app=%{app-name}\"",
    GET_CURRENT_WINDOW = "aerospace list-windows --focused --format 'id=%{window-id},app=%{app-name}'",
}

return {
    items = items,
    events = events,
    aerospace = aerospace,
}
