-- Event-source toggle: switches SketchyBar between Rift subscription events
-- and the AeroSpace fallback (left click). State is shared with
-- ~/.config/rift/subscribe.sh via ~/.config/sketchybar/.event_source.

-- == Modules ==
local constants = require("constants")
local settings = require("config.settings")
local ui = require("config.ui")
local aerospace = require("util.aerospace")

-- == Config ==
local name = constants.items.EVENT_SOURCE
local state_file = os.getenv("HOME") .. "/.config/sketchybar/.event_source"
local toggle_script = os.getenv("HOME") .. "/.config/sketchybar/helpers/event_source.sh"

-- == State ==
local source = "rift"

-- == Items ==
ui.container_gap("widgets.event_source.gap")

local event_source = sbar.add("item", name, {
    position = "right",
    update_freq = 2,
    icon = { drawing = false, padding_left = 0, padding_right = 0 },
    label = {
        string = "RIFT",
        width = "dynamic",
        padding_left = 0,
        padding_right = 0,
        color = settings.colors.white,
    },
    padding_left = settings.dimens.container.padding,
    padding_right = settings.dimens.container.padding,
    background = { drawing = false },
})

sbar.add("bracket", name .. ".bracket", { event_source.name }, {
    background = ui.container_style(),
})

ui.header("widgets.event_source.header", settings.icons.text.headers.event_source, "right")

-- == Actions ==
local function render()
    local rift = source == "rift"
    event_source:set({
        label = {
            string = rift and "RIFT" or "AERO",
            width = "dynamic",
            color = rift and settings.colors.white
                or settings.colors.with_alpha(settings.colors.white, settings.colors.alpha.dim),
        },
    })
end

local function read()
    sbar.exec("cat " .. state_file .. " 2>/dev/null", function(output)
        source = (output or ""):match("aerospace") and "aerospace" or "rift"
        render()
    end)
end

-- == Events ==
event_source:subscribe("mouse.clicked", function()
    sbar.exec(toggle_script .. " toggle")
end)

event_source:subscribe("event_source_changed", read)

-- With the Rift subscription events switched off, poll so the bar still
-- follows the window manager (Rift queries first, AeroSpace fallback).
event_source:subscribe("routine", function()
    if source == "aerospace" then aerospace.refresh() end
end)

-- == Init ==
read()
