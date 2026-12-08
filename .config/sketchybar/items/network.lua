-- Network upload/download graphs; labels show current rates and dim/brighten on hover.

-- == Modules ==
local settings = require("config.settings")
local ui = require("config.ui")

-- == Config ==
local graphLength = 50
local interface = "en0"

-- == State ==
local isHovered = false
local upload, download = "", ""
local shown_key
local pushHistory = ui.graph_feeder(graphLength)

-- == Helpers ==
-- Splits "<arrow>012 KBps" into the number and its unit.
local function parse_rate(rate)
    local num, unit = rate:match("([%d%.]+)%s*(%a+)")
    return tonumber(num) or 0, unit
end

local function graph_value(rate)
    local num, unit = parse_rate(rate)
    if unit == "Bps" then
        return num / 100000
    elseif unit == "KBps" then
        return num / 100
    elseif unit == "MBps" then
        return num * 10
    end
    return 0
end

local function is_idle(rate)
    local num, unit = parse_rate(rate)
    return num == 0 and unit == "Bps"
end

-- == Items ==
sbar.add("item", "wifi.background", {
    position = "q",
    icon = { drawing = false },
    label = { drawing = false },
    background = {
        border_color = settings.colors.gra4,
        height = 30,
        drawing = true,
    },
    width = 50,
    padding_right = 13,
})

local wifiDownGraph = sbar.add("graph", "wifi.Down", graphLength, {
    position = "q",
    graph = {
        color = settings.colors.gra4,
        fill_color = "0x00000000",
    },
    background = {
        border_color = { alpha = 0 },
        drawing = true,
        padding_left = 0,
    },
    icon = { drawing = false },
    label = {
        string = "\u{100129}dn ??%",
        font = { size = 10.0 },
        align = "right",
        padding_right = 0,
        width = 0,
        y_offset = -5,
    },
    padding_right = -46,
})

local wifiUpGraph = sbar.add("graph", "wifi.Up", graphLength, {
    position = "q",
    graph = {
        color = settings.colors.gra1,
        fill_color = "0x00000000",
    },
    background = {
        border_color = { alpha = 0 },
        drawing = true,
        padding_left = 0,
    },
    icon = { drawing = false },
    label = {
        string = "\u{100128}up ??%",
        font = { size = 10.0 },
        align = "right",
        padding_right = 0,
        width = 0,
        y_offset = 5,
    },
    padding_right = -50,
})

-- == Actions ==
-- Labels are bright while hovered (graph dimmed) and the other way round at rest.
local function style(graph, rate, active_color)
    local color = is_idle(rate) and settings.colors.gray or active_color
    local label_alpha, graph_alpha = 0.3, 1
    if isHovered then label_alpha, graph_alpha = 1, 0.3 end

    graph:set({
        label = { string = rate, color = settings.colors.with_alpha(color, label_alpha) },
        graph = { color = settings.colors.with_alpha(color, graph_alpha) },
    })
end

local function render(animate)
    -- Skip when nothing visible changed (an idle link reports the same text every tick).
    local key = upload .. "|" .. download .. "|" .. tostring(isHovered)
    if key == shown_key then return end
    shown_key = key

    local function apply()
        style(wifiUpGraph, upload, settings.colors.gra1)
        style(wifiDownGraph, download, settings.colors.gra4)
    end

    if animate then ui.animate(apply) else apply() end
end

-- == Events ==
wifiUpGraph:subscribe("network_update", function(env)
    upload = env.upload or upload
    download = env.download or download

    pushHistory({
        { wifiUpGraph, graph_value(upload) + 0.5 },
        { wifiDownGraph, 0.5 - graph_value(download) },
    })
    render(false)
end)

wifiUpGraph:subscribe("mouse.entered", function()
    isHovered = true
    render(true)
end)

wifiUpGraph:subscribe("mouse.exited", function()
    isHovered = false
    render(true)
end)

-- == Init ==
sbar.exec("killall network_load >/dev/null 2>&1; $CONFIG_DIR/helpers/event_providers/network_load/bin/network_load " ..
    interface .. " network_update 3.0 &")
