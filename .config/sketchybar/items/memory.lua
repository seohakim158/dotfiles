-- Memory graph (RAM usage) with a label that toggles to swap usage on hover.

-- == Modules ==
local settings = require("config.settings")
local ui = require("config.ui")

-- == Config ==
local graph_length = 50
local high_usage = 70
local mid_usage = 30

-- == State ==
local used_ram = 0
local used_swap = 0
local is_hovering = false
local shown_text, shown_color

local pushHistory = ui.graph_feeder(graph_length)

-- == Items ==
local ram_back = sbar.add("item", "memory.background", {
    position = "q",
    icon = { drawing = false },
    label = { drawing = false },
    background = {
        border_color = settings.colors.gra2,
        height = 30,
        drawing = true,
    },
    width = 44,
    padding_right = 8,
})

local ram = sbar.add("graph", "memory", graph_length, {
    position = "q",
    graph = { color = settings.colors.gra3 },
    background = {
        color = { alpha = 0 },
        border_color = { alpha = 0 },
        drawing = true,
        padding_left = 0,
    },
    icon = { drawing = false },
    label = {
        string = "mem ??%",
        font = { size = 10.0 },
        align = "right",
        padding_right = 0,
        width = 0,
        y_offset = 5,
    },
    padding_right = -45,
})

-- == Actions ==
-- Only talks to sketchybar when the text or colour actually changed.
local function render()
    local color = ui.level_color(used_ram, high_usage, mid_usage)
    local text
    if is_hovering then
        text = string.format("%s - %02d%%", settings.icons.text.geek.swap, used_swap)
    else
        text = string.format("%s - %02d%%", settings.icons.text.geek.mem, used_ram)
    end

    if text ~= shown_text or color ~= shown_color then
        ram:set({ label = { string = text, color = color }, graph = { color = color } })
    end
    if color ~= shown_color then
        ram_back:set({ background = { border_color = color } })
    end

    shown_text, shown_color = text, color
end

-- == Events ==
ram:subscribe("memory_update", function(env)
    used_ram = tonumber(env.used_ram) or 0
    used_swap = tonumber(env.used_swap) or 0

    pushHistory({ { ram, used_ram / 100 } })
    render()
end)

ram:subscribe("mouse.entered", function()
    is_hovering = true
    render()
end)

ram:subscribe("mouse.exited", function()
    is_hovering = false
    render()
end)

-- == Init ==
sbar.exec("killall memory_load >/dev/null 2>&1; $CONFIG_DIR/helpers/event_providers/memory_load/bin/memory_load memory_update 3.0 &")
