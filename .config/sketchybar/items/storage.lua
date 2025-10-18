local constants = require("constants")
local settings = require("config.settings")

local disk_icon = settings.icons.text.geek.disk

local disk_detail = sbar.add("item", "ssd.detail", {
    position = "q",
    y_offset = -5,
    width = 0,
    icon = { drawing = false },
    background = { drawing = false },
    label = {
        font = { size = 10.0 },
        width = 0,
        color = settings.colors.white,
        padding_right = 0,
    },
})

local disk = sbar.add("item", "ssd", {
    position = "q",
    background = { drawing = false },
    icon = {
        string = disk_icon,
        color = settings.colors.white,
    },
    label = {
        padding_left = 0,
        padding_right = 0,
        color = settings.colors.white,
    },
})

local disk_bracket = sbar.add("bracket", "ssd.bracket", {
    "ssd.detail",
    "ssd",
}, {
    background = { height = 28 },
})

local function hide_detail()
    disk_bracket:set({ background = { height = 28 } })
    disk_detail:set({ label = { width = 0 } })
    disk:set({
        label = {
            y_offset = 0,
            padding_left = 0,
            font = { size = 13.0 },
        },
    })
end

local function show_detail()
    disk_bracket:set({ background = { height = 35 } })
    disk_detail:set({ label = { width = "dynamic" } })
    disk:set({
        label = {
            y_offset = 5,
            padding_left = 37,
            font = { size = 10.0 },
        },
    })
end

local function toggle_detail()
    local width = disk_detail:query().label.width
    local should_draw = not width or width == 0
    sbar.animate("tanh", 15, should_draw and show_detail or hide_detail)
end

local function get_ssd_info()
    local h = io.popen("diskutil info /System/Volumes/Data")
    if not h then return "0", "0 / 0" end

    local total_bytes, used_bytes
    for line in h:lines() do
        local key, value = line:match("^%s*(.-):%s*(.-)%s*$")
        if key and value then
            if key == "Container Total Space" or key == "Disk Size" then
                total_bytes = tonumber(value:match("%((%d+) Bytes%)"))
            elseif key == "Volume Used Space" then
                used_bytes = tonumber(value:match("%((%d+) Bytes%)"))
            end
        end
    end
    h:close()

    if not total_bytes or not used_bytes or total_bytes == 0 then
        return "0", "0 / 0"
    end

    local percent = math.floor((used_bytes / total_bytes) * 100)
    local used_gb = tostring(math.floor(used_bytes / (1024 ^ 3))) .. "G"
    local total_gb = tostring(math.floor(total_bytes / (1024 ^ 3))) .. "G"

    return tostring(percent), used_gb .. "/" .. total_gb
end

local function get_color_for_percent(percent)
    local value = tonumber(percent)
    if not value then return settings.colors.white end

    if value >= 80 then
        return settings.colors.red
    elseif value >= 50 then
        return settings.colors.yellow
    else
        return settings.colors.green
    end
end

local function update_ssd()
    local percent, detail = get_ssd_info()
    local color = get_color_for_percent(percent)

    disk:set({
        icon = { color = color },
        label = {
            string = percent .. "%",
            color = color,
        },
    })

    disk_detail:set({
        label = {
            string = detail,
            color = color,
        },
    })
end

disk:subscribe("mouse.entered", function()
    sbar.animate("tanh", 15, show_detail)
end)
disk:subscribe("mouse.exited", function()
    sbar.animate("tanh", 15, hide_detail)
end)

disk:subscribe("mouse.clicked", function(env)
    if env.BUTTON == "right" then
        update_ssd()
        sbar.exec("open -a 'Disk Utility'")
    elseif env.BUTTON == "left" then
        toggle_detail()
    end
end)

update_ssd()
