local constants = require("constants")
local settings = require("config.settings")

local isCharging = false

-- Base items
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

local popupWidth = 250
local batteryBracket = sbar.add("bracket", constants.items.BATTERY .. ".bracket", { battery.name }, {
    popup = {
        align = "center",
        background = {
            drawing = true,
            height = 28,
            color = settings.colors.with_alpha(settings.colors.popup.bg, 0.0),
            border_color = settings.colors.bat,
        },
    },
})

local function makePopupItem(labelText, alignLeft)
    return sbar.add("item", {
        position = "popup." .. batteryBracket.name,
        background = { height = 16 },
        icon = {
            align = alignLeft and "left" or "center",
            string = labelText,
            width = popupWidth / 2,
            font = { size = settings.dimens.text.label },
        },
        label = { align = "right", string = "—", width = popupWidth / 2 },
    })
end

local header       = sbar.add("item", {
    position = "popup." .. batteryBracket.name,
    background = { height = 20 },
    icon = {
        align = "center",
        string = "Remaining: ?%",
        font = { size = 12, style = "bold" },
        width = popupWidth,
    },
    label = { drawing = false },
})

local currentCap   = makePopupItem("Current Capacity", true)

-- Existing rows
local capacity     = makePopupItem("Max Capacity:", true)
local designCap    = makePopupItem("Design Capacity:", true)
local cycleCount   = makePopupItem("Cycle Count:", true)
local temp         = makePopupItem("Temperature:", true)
local health       = makePopupItem("Health:", true)
local chargerWatts = makePopupItem("Charger Power:", true)
local manufacturer = makePopupItem("Manufacturer:", true)

-- Popup data population
local function populatePopup()
    sbar.exec("ioreg -r -c AppleSmartBattery", function(output)
        local rawMax       = output:match('"AppleRawMaxCapacity"%s*=%s*(%d+)')     -- max mAh
        local rawCurrent   = output:match('"AppleRawCurrentCapacity"%s*=%s*(%d+)') -- current mAh
        local design       = output:match('"DesignCapacity"%s*=%s*(%d+)')
        local cycles       = output:match('"CycleCount"%s*=%s*(%d+)')
        local tempVal      = output:match('"Temperature"%s*=%s*(%d+)')
        local adapterWatts = output:match('"Watts"=%s*(%d+)')
        local manuf        = output:match('"Manufacturer"="([^"]+)"')

        -- Compute current percentage
        local percent      = (rawCurrent and rawMax) and
            string.format("%.0f%%", (tonumber(rawCurrent) / tonumber(rawMax)) * 100) or "?"

        -- Health percentage
        local healthPct    = (rawMax and design) and string.format("%.1f%%", (tonumber(rawMax) / tonumber(design)) * 100) or
            "Unknown"
        local temperature  = tempVal and string.format("%.1f°C", tonumber(tempVal) / 100) or "Unknown"

        header:set({ icon = { string = "Remaining: " .. percent } })

        currentCap:set({ label = rawCurrent and (rawCurrent .. " mAh") or "Unknown" })

        -- Max capacity row
        capacity:set({ label = rawMax and (rawMax .. " mAh") or "Unknown" })
        designCap:set({ label = design and (design .. " mAh") or "Unknown" })
        cycleCount:set({ label = cycles or "Unknown" })
        temp:set({ label = temperature })
        health:set({ label = healthPct })
        chargerWatts:set({ label = adapterWatts and (adapterWatts .. " W") or "—" })
        manufacturer:set({ label = manuf or "Unknown" })
    end)
end

-- Animations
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

-- Main battery update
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
                icon = { string = icon, color = color },
                label = { string = lead .. label, color = color },
            })

            local hours, minutes = batteryInfo:match("(%d+):(%d+) remaining")
            local timeLabel
            if hours and minutes then
                timeLabel = string.format("%02d:%02d", tonumber(hours), tonumber(minutes))
                if timeLabel == "00:00" then
                    timeLabel = "FU:LL"
                end
            else
                timeLabel = isCharging and (charge == 100 and "FU:LL" or "HO:LD") or "CA:LC"
            end

            batteryDetail:set({
                label = { string = timeLabel, color = color },
            })
        end)
    end)
end)

-- Hover animation
battery:subscribe("mouse.entered", function()
    sbar.animate("tanh", 15, show_detail)
end)

battery:subscribe("mouse.exited", function()
    local popupVisible = batteryBracket:query().popup.drawing == "on"
    local bgColor = popupVisible and settings.colors.with_alpha(settings.colors.popup.bg, 0.3)
        or settings.colors.with_alpha(settings.colors.popup.bg, 0.0)

    sbar.animate("tanh", 15, function()
        battery:set({ background = { color = bgColor } })
        hide_detail()
    end)
end)

local function togglePopup()
    local popup = batteryBracket:query().popup
    local shouldDraw = popup.drawing == "off"

    if shouldDraw then
        batteryBracket:set({ popup = { drawing = true } })
        sbar.animate("tanh", 15, function()
            batteryBracket:set({
                popup = {
                    background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 0.7) }
                }
            })
        end)
        populatePopup()
    else
        sbar.animate("tanh", 15, function()
            batteryBracket:set({
                popup = {
                    background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 0.0) }
                }
            })
        end)
        sbar.delay(0.2, function()
            batteryBracket:set({ popup = { drawing = false } })
        end)
    end
end

battery:subscribe("mouse.clicked", function(env)
    if env.BUTTON == "right" then
        sbar.exec("open 'x-apple.systempreferences:com.apple.Battery-Settings.extension'")
    else
        togglePopup()
    end
end)

battery:subscribe("popup_escape", function()
    sbar.animate("tanh", 15, function()
        batteryBracket:set({ popup = { background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 0.0) } } })
        battery:set({ background = { color = settings.colors.with_alpha(settings.colors.bat, 0.0) } })
    end)
    sbar.delay(0.2, function()
        batteryBracket:set({ popup = { drawing = false } })
    end)
end)
