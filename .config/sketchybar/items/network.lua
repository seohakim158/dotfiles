local settings = require("config.settings")

local isHovered = false
local visible = true

sbar.exec(
    "killall network_load >/dev/null; $CONFIG_DIR/helpers/event_providers/network_load/bin/network_load en0 network_update 3.0 &")

sbar.add("item", "wifi.background", {
    position = "q",
    icon = { drawing = false },
    label = { drawing = false },
    background = {
        border_color = settings.colors.gra4, -- fix later
        height = 30,
        drawing = true,
    },
    width = 67,
    padding_right = 13,
})

local wifiDownGraph = sbar.add("graph", "wifi.Down", 50, {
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
    icon = {
        string = settings.icons.text.wifi.download,
        font = { size = 10.0 },
        align = "right",
        padding_right = 0,
        y_offset = -5,
    },
    label = {
        string = "dn ??%",
        font = { size = 10.0 },
        align = "right",
        padding_right = 0,
        width = 0,
        y_offset = -5,
    },
    padding_right = -49,
    update_freq = 3,
})

local wifiUpGraph = sbar.add("graph", "wifi.Up", 50, {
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
    icon = {
        string = settings.icons.text.wifi.upload,
        font = { size = 10.0 },
        align = "right",
        padding_right = 0,
        y_offset = 5,
    },
    label = {
        string = "up ??%",
        font = { size = 10.0 },
        align = "right",
        padding_right = 0,
        width = 0,
        y_offset = 5,
    },
    padding_right = -68,
    update_freq = 3,
})

local function parse_upload_value(upload)
    local num, unit = string.match(upload, "([%d%.]+)%s*(%a+)")
    num = tonumber(num or "0")

    if unit == "Bps" then
        return num / 100000
    elseif unit == "KBps" then
        return num / 100
    elseif unit == "MBps" then
        return num * 10
    else
        return 0
    end
end

wifiUpGraph:subscribe("network_update", function(env)
    if not visible then return end

    local upload = env.upload
    local download = env.download

    local upColor = (upload == "000 Bps") and settings.colors.gray or settings.colors.gra1
    local downColor = (download == "000 Bps") and settings.colors.gray or settings.colors.gra4

    wifiUpGraph:set({
        icon = { color = settings.colors.with_alpha(upColor, 1) },
    })

    wifiDownGraph:set({
        icon = { color = settings.colors.with_alpha(downColor, 1) },
    })

    if isHovered then
        wifiUpGraph:set({
            label = { string = upload, color = settings.colors.with_alpha(upColor, 1) },
            graph = { color = settings.colors.with_alpha(upColor, 0.3) },
        })

        wifiDownGraph:set({
            label = { string = download, color = settings.colors.with_alpha(downColor, 1) },
            graph = { color = settings.colors.with_alpha(downColor, 0.3) },
        })
    else
        wifiUpGraph:set({
            label = { string = upload, color = settings.colors.with_alpha(upColor, 0.3) },
            graph = { color = settings.colors.with_alpha(upColor, 1) },
        })

        wifiDownGraph:set({
            label = { string = download, color = settings.colors.with_alpha(downColor, 0.3) },
            graph = { color = settings.colors.with_alpha(downColor, 1) },
        })
    end

    wifiUpGraph:push({ parse_upload_value(upload) + 0.5 })
    wifiDownGraph:push({ 0.5 - parse_upload_value(download) })
end)

wifiUpGraph:subscribe("mouse.entered", function()
    if not visible then return end
    isHovered = true
    sbar.animate("tanh", 15, function()
        wifiUpGraph:set({
            label = { string = upload, color = settings.colors.with_alpha(settings.colors.gra1, 1) },
            graph = { color = settings.colors.with_alpha(settings.colors.gra1, 0.3) },
        })

        wifiDownGraph:set({
            label = { string = download, color = settings.colors.with_alpha(settings.colors.gra4, 1) },
            graph = { color = settings.colors.with_alpha(settings.colors.gra4, 0.3) },
        })
    end)
end)

wifiUpGraph:subscribe("mouse.exited", function()
    if not visible then return end
    isHovered = false
    sbar.animate("tanh", 15, function()
        wifiUpGraph:set({
            label = { string = upload, color = settings.colors.with_alpha(settings.colors.gra1, 0.3) },
            graph = { color = settings.colors.with_alpha(settings.colors.gra1, 1) },
        })

        wifiDownGraph:set({
            label = { string = download, color = settings.colors.with_alpha(settings.colors.gra4, 0.3) },
            graph = { color = settings.colors.with_alpha(settings.colors.gra4, 1) },
        })
    end)
end)
