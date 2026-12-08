-- SSD usage graph; label shows percent used, or space used on hover.

-- == Modules ==
local settings = require("config.settings")
local ui = require("config.ui")

-- == Config ==
local graph_length = 50
local high_usage = 80
local mid_usage = 50
local poll_seconds = 300 -- disk usage barely moves; there is no point checking more often

-- == State ==
local percent = 0
local used_space = "0"
local is_hovering = false
local shown_text, shown_color

local pushHistory = ui.graph_feeder(graph_length)

-- == Items ==
local disk_back = sbar.add("item", "ssd.background", {
    position = "q",
    icon = { drawing = false },
    label = { drawing = false },
    background = {
        border_color = settings.colors.gra3,
        height = 30,
        drawing = true,
    },
    width = 44,
    padding_right = 8,
})

local disk = sbar.add("graph", "ssd", graph_length, {
    position = "q",
    update_freq = poll_seconds,
    graph = { color = settings.colors.gra3 },
    background = {
        color = { alpha = 0 },
        border_color = { alpha = 0 },
        drawing = true,
    },
    icon = { drawing = false },
    label = {
        string = "",
        width = 0,
        align = "right",
        y_offset = 5,
        padding_right = 0,
        font = { size = 10.0 },
    },
    padding_right = -39,
})

-- == Actions ==
local function render()
    local color = ui.level_color(percent, high_usage, mid_usage)
    local text
    if is_hovering then
        text = string.format("%s - %s", settings.icons.text.geek.disk, used_space)
    else
        text = string.format("%s - %02d%%", settings.icons.text.geek.disk, percent)
    end

    if text ~= shown_text or color ~= shown_color then
        disk:set({ label = { string = text, color = color }, graph = { color = color } })
    end
    if color ~= shown_color then
        disk_back:set({ background = { border_color = color } })
    end

    shown_text, shown_color = text, color
end

-- Runs `df` in the background: sketchybar stays responsive while it works.
local function poll()
    sbar.exec("df -H /System/Volumes/Data | awk 'NR==2 { print $3, $5 }'", function(output)
        local used, capacity = (output or ""):match("^(%S+)%s+(%d+)%%")
        if not used then return end

        percent = tonumber(capacity)
        used_space = used

        pushHistory({ { disk, percent / 100 } })
        render()
    end)
end

-- == Events ==
disk:subscribe({ "routine", "system_woke" }, poll)

disk:subscribe("mouse.entered", function()
    is_hovering = true
    render()
end)

disk:subscribe("mouse.exited", function()
    is_hovering = false
    render()
end)

disk:subscribe("mouse.clicked", function(env)
    if env.BUTTON == "right" then
        sbar.exec("open -a 'Disk Utility'")
    end
end)

-- == Init ==
poll()
