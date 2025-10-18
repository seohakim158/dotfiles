local constants = require("constants")
local settings = require("config.settings")
local popupVisible = false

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
        padding_right = 7 + 7, --HARD CODED
        width = 0,
    },
    padding_right = settings.dimens.padding.spacing - 9, --HARD CODED
    -- background = { color = settings.colors.with_alpha(settings.colors.dirty_white, 0.0) },
    background = {
        drawing = true,
        height = 28,
        border_color = settings.colors.arp,
    },
})

local airpodsBracket = sbar.add("bracket", constants.items.AIRPODS .. ".bracket", { airpodsItem.name }, {
    popup = {
        align = "center",
        background = {
            color = settings.colors.with_alpha(settings.colors.popup.bg, 0.0),
            border_color = settings.colors.arp,
        },
    }
})

local function truncate_name(name, max_len)
    if #name > max_len then
        return name:sub(1, max_len - 1) .. "…"
    else
        return name
    end
end

local function get_airpods_battery(callback)
    sbar.exec('system_profiler SPBluetoothDataType', function(result)
        local function extract(label)
            local match = result:match(label .. ": (%d+)%%")
            return match or "--"
        end

        callback({
            left = extract("Left Battery Level"),
            right = extract("Right Battery Level"),
            case = extract("Case Battery Level"),
        })
    end)
end

local function updateAirpodsPresence()
    sbar.exec("SwitchAudioSource -t output -c", function(device)
        local name = device:sub(1, -2)
        local isAirpods = name:lower():match("airpods") ~= nil
        local truncated = truncate_name(name, 10)

        sbar.animate("tanh", 15, function()
            airpodsItem:set({
                icon = { width = isAirpods and "dynamic" or 0 },
                label = truncated,
                padding_right = isAirpods and -7 or -9,
            })
        end)
    end)
end

airpodsItem:subscribe("volume_change", function()
    updateAirpodsPresence()
end)

airpodsItem:subscribe("mouse.entered", function()
    -- sbar.animate("tanh", 15, function()
    --     airpodsItem:set({
    --         icon = { color = settings.colors.black },
    --         background = { color = settings.colors.with_alpha(settings.colors.dirty_white, 1.0) },
    --     })
    -- end)

    sbar.animate("tanh", 15, function()
        airpodsItem:set({ label = { width = "dynamic" } })
    end)
end)

airpodsItem:subscribe("mouse.exited", function()
    -- sbar.animate("tanh", 15, function()
    --     airpodsItem:set({
    --         icon = { color = settings.colors.arp },
    --         background = { color = settings.colors.with_alpha(settings.colors.dirty_white, 0.0) },
    --     })
    -- end)

    sbar.animate("tanh", 15, function()
        airpodsItem:set({
            label = { width = 0 },
            background = {
                color = popupVisible
                    and settings.colors.with_alpha(settings.colors.arp, 0.3)
                    or settings.colors.with_alpha(settings.colors.arp, 0.0)
            },
        })
    end)
end)

airpodsItem:subscribe("mouse.clicked", function()
    if not popupVisible then
        popupVisible = true

        sbar.animate("tanh", 15, function()
            airpodsItem:set({ label = { width = "dynamic" } })
        end)

        airpodsBracket:set({ popup = { drawing = true } })

        sbar.animate("tanh", 15, function()
            airpodsBracket:set({
                popup = {
                    background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 1.0) },
                },
            })
        end)

        sbar.exec("SwitchAudioSource -t output -c", function(device)
            sbar.add("item", constants.items.AIRPODS .. ".name", {
                position = "popup." .. airpodsBracket.name,
                align = "center",
                icon = {
                    string = settings.icons.text.airpods.full,
                    padding_right = 7,
                },
                label = device,
                padding_left = 3,
                padding_right = 15,
            })
        end)

        get_airpods_battery(function(battery)
            local function add(icon, label, value, i)
                sbar.add("item", constants.items.AIRPODS .. ".battery." .. i, {
                    position = "popup." .. airpodsBracket.name,
                    align = "center",
                    icon = icon,
                    padding_left = 3,
                    label = { string = label .. ": " .. value .. "%", color = settings.colors.white },
                })
            end
            add(settings.icons.text.airpods.left, " Left", battery.left, 1)
            add(settings.icons.text.airpods.right, " Right", battery.right, 2)
            add(settings.icons.text.airpods.case, "Case", battery.case, 3)
        end)
    else
        popupVisible = false

        sbar.animate("tanh", 15, function()
            airpodsBracket:set({
                popup = {
                    background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 0.0) },
                },
            })
        end)

        sbar.delay(0.2, function()
            airpodsBracket:set({ popup = { drawing = false } })
            sbar.remove("/" .. constants.items.AIRPODS .. "%.battery%..*/")
            sbar.remove("/" .. constants.items.AIRPODS .. ".name")
        end)
    end
end)

airpodsItem:subscribe("popup_escape", function()
    if popupVisible then
        popupVisible = false

        sbar.animate("tanh", 15, function()
            airpodsBracket:set({
                popup = {
                    background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 0.0) },
                },
            })
            airpodsItem:set({
                background = { color = settings.colors.with_alpha(settings.colors.arp, 0.0) },
                label = { width = 0 },
            })
        end)

        sbar.delay(0.2, function()
            airpodsBracket:set({ popup = { drawing = false } })
            sbar.remove("/" .. constants.items.AIRPODS .. "%.battery%..*/")
            sbar.remove("/" .. constants.items.AIRPODS .. ".name")
        end)
    end
end)

updateAirpodsPresence()
