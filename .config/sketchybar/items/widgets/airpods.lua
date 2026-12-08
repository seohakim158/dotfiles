-- AirPods widget: shows the output device name when AirPods are active; popup shows battery levels.

-- == Modules ==
local constants = require("constants")
local settings = require("config.settings")
local ui = require("config.ui")
local shell = require("util.shell")

-- == Config ==
local bracket_name = constants.items.AIRPODS .. ".bracket"
local popup_position = "popup." .. bracket_name

-- == State ==
local last_name = nil

-- == Helpers ==
local function truncate_name(name, max_len)
    if #name > max_len then
        return name:sub(1, max_len - 1) .. "…"
    end
    return name
end

local function isAirpods(name)
    return name:lower():find("airpods", 1, true) ~= nil
end

-- == Items ==
local airpodsItem = sbar.add("item", constants.items.AIRPODS, {
    position = "right",
    icon = {
        string = settings.icons.text.airpods.full,
        color = settings.colors.arp,
        font = { size = 14 },
        width = 38,
        align = "center",
    },
    label = {
        color = settings.colors.arp,
        padding_left = 0,
        padding_right = 7 + 7,
        width = 0,
    },
    padding_right = settings.dimens.padding.spacing - 9,
    background = {
        drawing = true,
        border_color = settings.colors.arp,
    },
})

local airpodsBracket = sbar.add("bracket", bracket_name, { airpodsItem.name }, {
    popup = ui.popup_style(settings.colors.arp),
})

-- Popup rows exist once and are only re-filled when the popup opens.
local function popupRow(suffix, icon, extra)
    local props = {
        position = popup_position,
        align = "center",
        icon = icon,
        label = "",
        padding_left = 3,
    }
    for k, v in pairs(extra or {}) do props[k] = v end
    return sbar.add("item", constants.items.AIRPODS .. "." .. suffix, props)
end

local deviceRow = popupRow("name", { string = settings.icons.text.airpods.full, padding_right = 7 }, { padding_right = 15 })
local batteryRows = {
    left = popupRow("battery.1", settings.icons.text.airpods.left),
    right = popupRow("battery.2", settings.icons.text.airpods.right),
    case = popupRow("battery.3", settings.icons.text.airpods.case),
}
local batteryLabels = { left = " Left", right = " Right", case = "Case" }

-- == Actions ==
local function updatePresence()
    sbar.exec("SwitchAudioSource -t output -c", function(output)
        local name = shell.trim(output)
        if name == last_name then return end
        last_name = name

        local active = isAirpods(name)
        ui.animate(function()
            airpodsItem:set({
                icon = { width = active and "dynamic" or 0 },
                label = truncate_name(name, 10),
                padding_right = active and -2 or -9,
            })
        end)
    end)
end

local function setBatteries(levels)
    for key, row in pairs(batteryRows) do
        row:set({ label = { string = batteryLabels[key] .. ": " .. (levels[key] or "--") .. "%" } })
    end
end

local function fillPopup()
    setBatteries({})

    sbar.exec("SwitchAudioSource -t output -c", function(output)
        local name = shell.trim(output)
        deviceRow:set({ label = name })

        -- system_profiler is slow, so it only runs when AirPods are actually the output device.
        if not isAirpods(name) then return end

        sbar.exec("system_profiler SPBluetoothDataType 2>/dev/null | grep 'Battery Level'", function(profile)
            setBatteries({
                left = profile:match("Left Battery Level: (%d+)%%"),
                right = profile:match("Right Battery Level: (%d+)%%"),
                case = profile:match("Case Battery Level: (%d+)%%"),
            })
        end)
    end)
end

local popup = ui.popup_controller(airpodsItem, airpodsBracket, settings.colors.arp, {
    on_open = function()
        ui.animate(function()
            airpodsItem:set({ label = { width = "dynamic" } })
        end)
        fillPopup()
    end,
    escape_only_when_open = true,
    escape_item_props = { label = { width = 0 } },
})

-- == Events ==
-- Volume events come in floods while the volume keys are held; only look at the device when they settle.
local checkDevice = ui.debounce(0.4, updatePresence)
airpodsItem:subscribe("volume_change", function() checkDevice() end)

ui.expand_label_on_hover(airpodsItem)

airpodsItem:subscribe("mouse.clicked", popup.toggle)
airpodsItem:subscribe("popup_escape", popup.escape)

-- == Init ==
updatePresence()
