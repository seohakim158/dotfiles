local constants = require("constants")
local settings = require("config.settings")

os.execute("pgrep -f 'helpers/event_providers/clock' >/dev/null || ~/.config/sketchybar/helpers/event_providers/clock &")

local show_seconds = false
local show_date = true

local clockBorder = sbar.add("item", constants.items.CALENDAR .. ".border", {
    position = "right",
    icon = { drawing = false },
    padding_left = -142,
    label = {
        width = 142,
        color = settings.colors.transparent
    },
    background = {
        drawing = true,
        border_color = settings.colors.clk,
    },
})

sbar.add("item", constants.items.CALENDAR .. ".spacer", {
    position = "right",
    width = 10,
    icon = { drawing = false },
    label = { drawing = false },
    background = { drawing = false },
})

local clock = sbar.add("item", constants.items.CALENDAR, {
    position = "right",
    icon = {
        font = { size = settings.dimens.text.label, style = "bold" },
        padding_right = 0,
        width = 84,
        align = "right",
        color = settings.colors.clk,
    },
    label = {
        width = 48,
        color = settings.colors.clk,
    },
    padding_left = 9 + settings.dimens.graphics.background.border_width * 2,
    padding_right = -1,
    background = { drawing = false },
})

clock:subscribe("mouse.entered", function()
    if not show_seconds or not show_date then
        sbar.animate("tanh", 15, function()
            clock:set({
                icon = { width = 84 },
                label = { width = 70 },
            })
            clockBorder:set({ padding_left = -164, label = { width = 164 } })
        end)
    end
end)

clock:subscribe("mouse.exited", function()
    if not show_seconds or not show_date then
        sbar.animate("tanh", 15, function()
            clock:set({
                icon = { width = show_date and 84 or 0 },
                label = { width = show_seconds and 70 or 48 },
            })
            clockBorder:set({ padding_left = show_seconds and (show_date and -164 or -80) or (show_date and -142 or -58), label = { width = (show_date and 84 or 0) + (show_seconds and 70 or 48) + 10 } })
        end)
    end
end)

clock:subscribe("mouse.clicked", function(env)
    if env.BUTTON == "left" then
        show_date = not show_date
    elseif env.BUTTON == "right" then
        show_seconds = not show_seconds
    end
end)
