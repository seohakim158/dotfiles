-- Battery widget: icon + percent, time remaining on hover, detailed health popup on click.

-- == Modules ==
local constants = require("constants")
local settings = require("config.settings")
local ui = require("config.ui")

-- == Config ==
local popupWidth = 196
local bracket_name = constants.items.BATTERY .. ".bracket"
local popup_position = "popup." .. bracket_name

-- == Helpers ==
local function makePopupItem(labelText)
    return sbar.add("item", {
        position = popup_position,
        background = { height = 16 },
        icon = {
            align = "left",
            string = labelText,
            width = popupWidth / 2,
            font = { size = settings.dimens.text.label },
        },
        label = { align = "right", string = "—", width = popupWidth / 2 },
    })
end

-- Returns the icon and color for the current charge state.
local function getBatteryStyle(found, charge, plugged)
    local icon = settings.icons.text.battery
    local color = settings.colors.bat

    if plugged then return icon.charging, color end
    if found and charge > 75 then return icon._100, color end
    if found and charge > 50 then return icon._75, color end
    if found and charge > 25 then return icon._50, settings.colors.gra2 end
    if found and charge > 10 then return icon._25, settings.colors.orange end
    return icon._0, settings.colors.gra1
end

local function getTimeLabel(batteryInfo, plugged, charge)
    local hours, minutes = batteryInfo:match("(%d+):(%d+) remaining")
    if hours and minutes then
        local label = string.format("%02d:%02d", tonumber(hours), tonumber(minutes))
        return label == "00:00" and "FU:LL" or label
    end
    return plugged and (charge == 100 and "FU:LL" or "HO:LD") or "CA:LC"
end

-- == Items ==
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
    padding_right = 2,
})

local battery = sbar.add("item", constants.items.BATTERY, {
    position = "right",
    update_freq = 120,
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
        border_color = settings.colors.bat,
    },
    padding_left = 0,
    padding_right = -10,
})

local batteryBracket = sbar.add("bracket", bracket_name, { battery.name }, {
    popup = ui.popup_style(settings.colors.bat, true),
})

local header = sbar.add("item", {
    position = popup_position,
    background = { height = 20 },
    icon = {
        align = "center",
        string = "Remaining: ?%",
        font = { size = 12, style = "bold" },
        color = settings.colors.bat,
        width = popupWidth,
    },
    label = { drawing = false },
})

local currentCap = makePopupItem("Current:")
local capacity = makePopupItem("Max:")
local designCap = makePopupItem("Design:")
local cycleCount = makePopupItem("Cycle Count:")
local temp = makePopupItem("Temperature:")
local health = makePopupItem("Health:")
local chargerWatts = makePopupItem("Charger Power:")
local manufacturer = makePopupItem("Manufacturer:")

-- == Actions ==
local function populatePopup()
    sbar.exec("ioreg -r -c AppleSmartBattery", function(output)
        local rawMax       = output:match('"AppleRawMaxCapacity"%s*=%s*(%d+)')
        local rawCurrent   = output:match('"AppleRawCurrentCapacity"%s*=%s*(%d+)')
        local design       = output:match('"DesignCapacity"%s*=%s*(%d+)')
        local cycles       = output:match('"CycleCount"%s*=%s*(%d+)')
        local tempVal      = output:match('"Temperature"%s*=%s*(%d+)')
        local adapterWatts = output:match('"Watts"=%s*(%d+)')
        local manuf        = output:match('"Manufacturer"="([^"]+)"')

        local percent      = (rawCurrent and rawMax) and
            string.format("%.0f%%", (tonumber(rawCurrent) / tonumber(rawMax)) * 100) or "?"
        local healthPct    = (rawMax and design) and
            string.format("%.1f%%", (tonumber(rawMax) / tonumber(design)) * 100) or "Unknown"
        local temperature  = tempVal and string.format("%.1f°C", tonumber(tempVal) / 100) or "Unknown"

        header:set({ icon = { string = "Remaining: " .. percent } })

        currentCap:set({ label = rawCurrent and (rawCurrent .. " mAh") or "Unknown" })
        capacity:set({ label = rawMax and (rawMax .. " mAh") or "Unknown" })
        designCap:set({ label = design and (design .. " mAh") or "Unknown" })
        cycleCount:set({ label = cycles or "Unknown" })
        temp:set({ label = temperature })
        health:set({ label = healthPct })
        chargerWatts:set({ label = adapterWatts and (adapterWatts .. " W") or "—" })
        manufacturer:set({ label = manuf or "Unknown" })
    end)
end

local function hide_detail()
    batteryDetail:set({ label = { width = 0 } })
    battery:set({
        label = {
            y_offset = 0,
            font = { size = 12.0 },
            padding_left = 7,
            padding_right = 12,
        },
        background = { height = 30 },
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
        background = { height = 35 },
    })
end

local function updateBattery()
    -- One shell call for both the charge state and low power mode.
    sbar.exec("pmset -g batt; echo '@@'; pmset -g | grep lowpowermode", function(output)
        local batteryInfo, lowPower = output:match("^(.-)@@\n(.*)$")
        batteryInfo = batteryInfo or output

        local found, _, charge = batteryInfo:find("(%d+)%%")
        charge = found and tonumber(charge) or nil

        local plugged = batteryInfo:find("AC Power") ~= nil
        local icon, color = getBatteryStyle(found, charge, plugged)
        if lowPower and lowPower:match("lowpowermode%s+1") then
            color = settings.colors.gra2
        end

        local label = charge and ((charge < 10 and "0" or "") .. charge .. "%") or "?"

        battery:set({
            icon = { string = icon, color = color },
            label = { string = label, color = color },
        })

        batteryDetail:set({
            label = { string = getTimeLabel(batteryInfo, plugged, charge), color = color },
        })
    end)
end

local popup = ui.popup_controller(battery, batteryBracket, settings.colors.bat, {
    on_open = populatePopup,
})

-- == Events ==
battery:subscribe({ "routine", "power_source_change", "system_woke" }, updateBattery)

battery:subscribe("mouse.entered", function()
    ui.animate(show_detail)
end)

battery:subscribe("mouse.exited", function()
    ui.animate(hide_detail)
end)

battery:subscribe("mouse.clicked", function(env)
    if env.BUTTON == "right" then
        sbar.exec("open 'x-apple.systempreferences:com.apple.Battery-Settings.extension'")
    else
        popup.toggle()
    end
end)

battery:subscribe("popup_escape", popup.escape)

-- == Init ==
updateBattery()
