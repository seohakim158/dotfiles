-- CPU graph (user/sys load) with a label that toggles to temperature on hover.

-- == Modules ==
local settings = require("config.settings")
local ui = require("config.ui")

-- == Config ==
local graph_length = 50
local high_load = 70
local mid_load = 30

-- == State ==
local total_load = 0
local temp_text = "??C"
local is_hovering = false
local shown_text, shown_color

local pushHistory = ui.graph_feeder(graph_length)

-- == Items ==
local cpu_back = sbar.add("item", "cpu.background", {
    position = "q",
    icon = { drawing = false },
    label = { drawing = false },
    background = {
        border_color = settings.colors.gra1,
        height = 30,
        drawing = true,
    },
    width = 52,
    padding_right = 7,
})

local cpu_sys = sbar.add("graph", "cpu.sys", graph_length, {
    position = "q",
    graph = { color = settings.colors.gra4 },
    background = {
        color = { alpha = 0 },
        border_color = { alpha = 0 },
        drawing = true,
        padding_left = 0,
        padding_right = -70,
    },
})

local cpu_user = sbar.add("graph", "cpu.user", graph_length, {
    position = "q",
    graph = { color = settings.colors.gra1 },
    background = {
        color = { alpha = 0 },
        border_color = { alpha = 0 },
        drawing = true,
    },
    icon = { drawing = false },
    label = {
        string = "cpu ??%",
        font = { size = 10.0 },
        align = "right",
        padding_right = 0,
        width = 0,
        y_offset = 5,
    },
    padding_left = 5,
    padding_right = -71,
})

-- == Actions ==
-- Only talks to sketchybar when the text or colour actually changed.
local function render()
    local color = ui.level_color(total_load, high_load, mid_load)
    local text
    if is_hovering then
        text = string.format("%s - %s", settings.icons.text.geek.temp, temp_text)
    else
        text = string.format("%s - %02d%%", settings.icons.text.geek.cpu, total_load)
    end

    if text ~= shown_text or color ~= shown_color then
        cpu_user:set({ label = { string = text, color = color } })
    end
    if color ~= shown_color then
        cpu_back:set({ background = { border_color = color } })
    end

    shown_text, shown_color = text, color
end

-- == Events ==
cpu_user:subscribe("cpu_update", function(env)
    local user = tonumber(env.user_load) or 0
    local sys = tonumber(env.sys_load) or 0
    local temp = tonumber(env.temp)

    total_load = tonumber(env.total_load) or 0
    temp_text = (temp and temp > 0) and (temp .. "C") or "??C"

    pushHistory({ { cpu_user, user / 100 }, { cpu_sys, sys / 100 } })
    render()
end)

cpu_user:subscribe("mouse.entered", function()
    is_hovering = true
    render()
end)

cpu_user:subscribe("mouse.exited", function()
    is_hovering = false
    render()
end)

cpu_user:subscribe("mouse.clicked", function()
    sbar.exec("open -a 'Activity Monitor'")
end)

-- == Init ==
sbar.exec("killall cpu_load >/dev/null 2>&1; $CONFIG_DIR/helpers/event_providers/cpu_load/bin/cpu_load cpu_update 3.0 &")
