-- Themes popup: theme picker, Zen mode (hide everything but the clock) and Windows mode (hide the bar items).

-- == Modules ==
local constants = require("constants")
local settings = require("config.settings")
local ui = require("config.ui")
local state = require("config.state")

-- == Config ==
local popupWidth = 150
local bracket_name = constants.items.MAC_WINDOWS_TOGGLE .. ".bracket"
local popup_position = "popup." .. bracket_name

local theme_buttons_config = {
    { theme = "normal",     text = "Normal",     color = 0xfffab387 },
    { theme = "catppuccin", text = "Catppuccin", color = 0xFFB7E0FF },
    { theme = "dull",       text = "Dull",       color = 0xffA0A0A0 },
    { theme = "waves",      text = "Waves",      color = 0xff98CDF5 },
    { theme = "tahoe",      text = "Tahoe",      color = 0xffd8d9ff },
    { theme = "blur",       text = "Blur",       color = 0xffa74410 },
}

local zen_color = 0xFFDCC8FF

-- Items that stay visible in Zen mode.
local zen_keep = {
    [constants.items.CALENDAR] = true,
    [constants.items.CALENDAR .. ".spacer"] = true,
    [constants.items.CALENDAR .. ".border"] = true,
    ["apple"] = true,
    [constants.items.MAC_WINDOWS_TOGGLE] = true,
    [constants.items.MAC_WINDOWS_TOGGLE .. ".zen"] = true,
    [bracket_name] = true,
}

-- Bottom gap aerospace leaves for the bar (px) in each mode.
local aerospace_gap = { mac = 7, windows = 40 }

-- == State ==
local zen_mode = false

-- == Helpers ==
-- Hides every bar item (or every item not in `keep`) with plain sketchybar messages: no processes.
local function hideItems(keep)
    for _, item in ipairs((sbar.query("bar") or {}).items or {}) do
        if not (keep and keep[item]) then
            sbar.set(item, { drawing = false, updates = false })
        end
    end
end

-- Only rewrites aerospace.toml and reloads aerospace when the value actually differs.
local function setAerospaceGap(pixels)
    sbar.exec(string.format(
        "f=\"$HOME/.config/aerospace/aerospace.toml\"; " ..
        "grep -q '^outer\\.bottom = %d$' \"$f\" || { sed -i '' 's/^outer\\.bottom = .*/outer.bottom = %d/' \"$f\" && aerospace reload-config; }",
        pixels, pixels))
end

local function hoverFill(item, color)
    item:subscribe("mouse.entered", function()
        item:set({ background = { color = settings.colors.with_alpha(color, 0.4) } })
    end)
    item:subscribe("mouse.exited", function()
        item:set({ background = { color = settings.colors.transparent } })
    end)
end

local function popupButton(props)
    local item = sbar.add("item", props.name, {
        position = popup_position,
        icon = {
            align = "left",
            string = props.icon,
            color = props.icon_color,
            font = { size = props.icon_size },
            padding_left = props.icon_padding,
            padding_right = 0,
        },
        label = {
            align = "left",
            string = props.text,
            color = settings.colors.white,
            font = { size = 12.0 },
        },
        padding_left = 1,
        width = popupWidth,
    })
    hoverFill(item, props.hover_color)
    return item
end

-- == Items ==
local mac_windows_toggle = sbar.add("item", constants.items.MAC_WINDOWS_TOGGLE, {
    position = "e",
    icon = {
        string = settings.icons.text.change,
        color = settings.colors.acc1,
        font = { size = 14.0 },
    },
    label = {
        width = 0,
        padding_left = 0,
        color = settings.colors.acc1,
        string = "Themes",
        font = { size = 12.0 },
    },
    background = {
        drawing = true,
        border_color = settings.colors.acc1,
    },
    padding_left = 10,
})

sbar.add("item", constants.items.MAC_WINDOWS_TOGGLE .. ".padding", {
    width = settings.dimens.padding.label,
})

local toggleBracket = sbar.add("bracket", bracket_name, { mac_windows_toggle.name }, {
    popup = ui.popup_style(settings.colors.acc1, true),
})

sbar.add("item", {
    position = popup_position,
    background = { height = 25 },
    icon = {
        align = "center",
        string = "Select Theme",
        font = { size = 12, style = "bold" },
        width = popupWidth,
        color = settings.colors.white,
    },
    label = { drawing = false },
})

local popup = ui.popup_controller(mac_windows_toggle, toggleBracket, settings.colors.acc1)

-- == Actions ==
local function switchTheme(theme)
    local mode = state.read()
    state.write(mode, theme)
    popup.close()
    sbar.exec("sketchybar --reload")
end

local function toggleZenMode()
    if zen_mode then
        zen_mode = false
        sbar.exec("sketchybar --reload")
        return
    end

    zen_mode = true
    hideItems(zen_keep)
    sbar.trigger("popup_escape")
end

local function enterWindowsMode()
    hideItems()
    sbar.bar({ color = 0xff000000 })
    setAerospaceGap(aerospace_gap.windows)
    sbar.exec("sketchybartwo --bar hidden=off")
    state.write(1, select(2, state.read()))

    popup.close()
end

local function applyStartupState()
    if state.read() == 0 then
        sbar.exec("sketchybartwo --bar hidden=on")
        setAerospaceGap(aerospace_gap.mac)
        return
    end

    sbar.exec("sketchybartwo --bar hidden=off")
    setAerospaceGap(aerospace_gap.windows)
    sbar.bar({ color = 0xff000000 })
    -- The other items are created after this one, so hide them once the config has finished loading.
    sbar.delay(0.1, function() hideItems() end)
end

-- == Popup buttons ==
for _, config in ipairs(theme_buttons_config) do
    local button = popupButton({
        name = constants.items.MAC_WINDOWS_TOGGLE .. ".theme." .. config.theme,
        icon = "●",
        icon_color = config.color,
        icon_size = 16.0,
        icon_padding = 15,
        text = config.text,
        hover_color = config.color,
    })
    button:subscribe("mouse.clicked", function() switchTheme(config.theme) end)
end

popupButton({
    name = constants.items.MAC_WINDOWS_TOGGLE .. ".zen",
    icon = settings.icons.text.peace,
    icon_color = zen_color,
    icon_size = 12.0,
    icon_padding = 13,
    text = "Zen",
    hover_color = zen_color,
}):subscribe("mouse.clicked", toggleZenMode)

popupButton({
    name = constants.items.MAC_WINDOWS_TOGGLE .. ".windows",
    icon = settings.icons.text.windows,
    icon_color = settings.colors.white,
    icon_size = 12.0,
    icon_padding = 15,
    text = "Windows",
    hover_color = settings.colors.acc1,
}):subscribe("mouse.clicked", enterWindowsMode)

-- == Events ==
ui.expand_label_on_hover(mac_windows_toggle)

mac_windows_toggle:subscribe("mouse.clicked", popup.toggle)
mac_windows_toggle:subscribe("popup_escape", popup.escape)

-- == Init ==
applyStartupState()
