local constants = require("constants")
local settings = require("config.settings")

os.execute("pgrep -f 'helpers/event_providers/clock' >/dev/null || ~/.config/sketchybar/helpers/event_providers/clock &")

local show_seconds = false
local show_date = true

local clock_border = sbar.add("item", constants.items.CALENDAR .. ".border", {
    position = "right",
    padding_left = -142,
    icon = { drawing = false },
    label = {
        padding_left = 12,
        padding_right = 12,
        width = 140,
        color = settings.colors.transparent,
    },
    background = {
        drawing = true,
        height = 28,
        border_color = settings.colors.clk,
    },
})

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
        align = "right",
        width = 73,
        padding_left = 0,
        padding_right = -2,
        color = settings.colors.clk,
    },
    label = {
        width = 49,
        color = settings.colors.clk,
    },
    background = { drawing = false },
    padding_left = 9 + settings.dimens.padding.spacing,
    padding_right = 1,
})

clock:subscribe("mouse.entered", function(env)
    sbar.animate("tanh", 15, function()
        clock:set({
            icon = { width = 73, padding_right = -2 },
            label = { width = 71 },
            padding_left = 8 + settings.dimens.padding.spacing,
            padding_right = -20,
        })
        clock_border:set({
            label = { width = 160 }
        })
    end)
end)

clock:subscribe("mouse.exited", function(env)
    sbar.animate("tanh", 15, function()
        clock:set({
            icon = {
                width = show_date and 73 or 0,
                padding_right = show_date and -2 or 7
            },
            label = { width = show_seconds and 71 or 49 },
            padding_right = show_date and (show_seconds and -20 or 1) or 7,
            padding_left = (show_date and (show_seconds and 8 or 9) or 2) + settings.dimens.padding.spacing
        })

        clock_border:set({
            label = { width = show_date and (show_seconds and 160 or 140) or (show_seconds and 83 or 61) }
        })
    end)
end)

clock:subscribe("mouse.clicked", function(env)
    if env.BUTTON == "left" then
        show_date = not show_date
    elseif env.BUTTON == "right" then
        show_seconds = not show_seconds
    end

    sbar.animate("tanh", 15, function()
        clock:set({
            icon = {
                width = show_date and 73 or 0,
                padding_right = show_date and -2 or 7
            },
            label = { width = show_seconds and 71 or 49 },
            padding_right = show_date and (show_seconds and -20 or 1) or 7,
            padding_left = (show_date and (show_seconds and 8 or 9) or 2) + settings.dimens.padding.spacing
        })

        clock_border:set({
            label = { width = show_date and (show_seconds and 160 or 140) or (show_seconds and 83 or 61) }
        })
    end)
end)
