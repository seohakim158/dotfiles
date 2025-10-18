local constants = require("constants")
local settings = require("config.settings")

local isCharging = false

local batteryDetail = sbar.add("item", constants.items.BATTERY .. ".detail", {
    position = "right",
    y_offset = -5,
    width = 0,
    icon = { drawing = false },
    background = { drawing = false },
    label = {
        font = { size = 10.0 },
        width = 0,
        color = settings.colors.bat,
        padding_left = 0,
        padding_right = 0,
    },
    padding_right = 7,
})

local battery = sbar.add("item", constants.items.BATTERY, {
    position = "right",
    update_freq = 60,
    icon = {
        padding_left = 12,
        padding_right = 0,
        color = settings.colors.bat,
    },
    label = {
        font = { size = 12.0 },
        padding_left = 7,
        padding_right = 12,
        color = settings.colors.bat,
    },
    background = {
        drawing = true,
        height = 28,
        border_color = settings.colors.bat,
    },
    padding_left = 0,
    padding_right = -5,
})

local function hide_detail()
    batteryDetail:set({ label = { width = 0 } })
    battery:set({
        label = {
            y_offset = 0,
            font = { size = 12.0 },
            padding_left = 7,
            padding_right = 12,
        },
        background = { height = 28 }
    })
end

local function show_detail()
    batteryDetail:set({ label = { width = "dynamic" } })
    battery:set({
        label = {
            y_offset = 5,
            font = { size = 10.0 },
            padding_left = 17,
        },
        background = { height = 35 }
    })
end

battery:subscribe({ "routine", "power_source_change", "system_woke" }, function()
    sbar.exec("pmset -g batt", function(batteryInfo)
        local icon = "!"
        local label = "?"
        local color = settings.colors.bat

        local found, _, charge = batteryInfo:find("(%d+)%%")
        if found then
            charge = tonumber(charge)
            label = charge .. "%"
        end

        local charging = batteryInfo:find("AC Power") ~= nil
        isCharging = charging

        if charging then
            icon = settings.icons.text.battery.charging
        else
            if found and charge > 75 then
                icon = settings.icons.text.battery._100
            elseif found and charge > 50 then
                icon = settings.icons.text.battery._75
            elseif found and charge > 25 then
                icon = settings.icons.text.battery._50
                color = settings.colors.yellow
            elseif found and charge > 10 then
                icon = settings.icons.text.battery._25
                color = settings.colors.orange
            else
                icon = settings.icons.text.battery._0
                color = settings.colors.red
            end
        end

        sbar.exec("pmset -g | grep lowpowermode", function(lpm)
            if lpm:match("lowpowermode%s+1") then
                color = settings.colors.yellow
            end

            local lead = (found and charge < 10) and "0" or ""

            battery:set({
                icon = {
                    string = icon,
                    color = color,
                },
                label = {
                    string = lead .. label,
                    color = color,
                },
            })

            local hours, minutes = batteryInfo:match("(%d+):(%d+) remaining")
            local timeLabel

            if hours and minutes then
                timeLabel = string.format("%02d:%02d", tonumber(hours), tonumber(minutes))
                if timeLabel == "00:00" then
                    timeLabel = "FU:LL"
                end
            else
                timeLabel = isCharging and "HO:LD" or "CA:LC"
            end

            batteryDetail:set({
                label = {
                    string = timeLabel,
                    color = color,
                },
            })
        end)
    end)
end)

battery:subscribe("mouse.entered", function()
    sbar.animate("tanh", 15, show_detail)
end)

battery:subscribe("mouse.exited", function()
    sbar.animate("tanh", 15, hide_detail)
end)

battery:subscribe("mouse.clicked", function()
    sbar.exec("open 'x-apple.systempreferences:com.apple.Battery-Settings.extension'")
end)
