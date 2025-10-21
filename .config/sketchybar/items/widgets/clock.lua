local constants = require("constants")
local settings = require("config.settings")

os.execute("pgrep -f 'helpers/event_providers/clock' >/dev/null || ~/.config/sketchybar/helpers/event_providers/clock &")

local show_seconds = false
local show_date = true

local clock_spacer = sbar.add("item", constants.items.CALENDAR .. ".spacer", {
    position = "right",
    width = 10,
    icon = { drawing = false },
    label = { drawing = false },
    background = { drawing = false },
})

local clock = sbar.add("item", constants.items.CALENDAR, {
    position = "right",
    icon = {
        font = { size = settings.dimens.text.label },
        padding_right = 0,
        width = 84,
        align = "right",
        color = settings.colors.clk,
    },
    label = {
        width = 48,
        color = settings.colors.clk,
    },
    background = { drawing = false },
})

sbar.add("bracket", { constants.items.CALENDAR, constants.items.CALENDAR .. ".spacer" }, {
    background = {
        drawing = true,
        height = 28,
        border_color = settings.colors.clk,
    },
})

clock:subscribe("mouse.entered", function(env)
    sbar.animate("tanh", 15, function()
        clock:set({
            icon = { width = 84 },
            label = { width = 70 },
        })
    end)
end)

clock:subscribe("mouse.exited", function(env)
    sbar.animate("tanh", 15, function()
        clock:set({
            icon = { width = show_date and 84 or 0 },
            label = { width = show_seconds and 70 or 48 },
        })
    end)
end)

clock:subscribe("mouse.clicked", function(env)
    if env.BUTTON == "left" then
        show_date = not show_date
    elseif env.BUTTON == "right" then
        show_seconds = not show_seconds
    end
end)
