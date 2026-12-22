-- Volume widget: percent in the bar, output-device list in the popup, scroll to adjust.

-- == Modules ==
local constants = require("constants")
local settings = require("config.settings")
local ui = require("config.ui")
local shell = require("util.shell")

-- == State ==
local deviceItems = {}
local airpods_battery = nil -- cached "L x%   R y%   Case z%" text (only levels macOS reports)

-- == Items ==
ui.container_gap("widgets.volume.gap")

local volumeValue = sbar.add("item", constants.items.VOLUME .. ".value", {
    position = "right",
    icon = { drawing = false, padding_left = 0, padding_right = 0 },
    label = {
        string = "??",
        width = "dynamic",
        color = settings.colors.white,
        padding_left = 0,
        padding_right = 0,
    },
    padding_right = settings.dimens.container.padding,
    padding_left = settings.dimens.container.padding,
    background = { drawing = false },
})

sbar.add("bracket", constants.items.VOLUME .. ".bracket", { volumeValue.name }, {
    background = ui.container_style(),
})

-- The popup opens from the header and is left aligned with it.
local volumeHeader = ui.header("widgets.volume.header", settings.icons.text.headers.volume, "right", {
    popup = ui.popup_style(true),
})
local popup_position = "popup." .. volumeHeader.name

-- == Actions ==
local function showVolume(volume)
    volumeValue:set({
        label = {
            string = tostring(volume),
            width = "dynamic",
        },
    })
end

local function onVolumeChange(env)
    showVolume(tonumber(env.INFO) or 0)
end

-- Scroll events are summed up so a fast scroll runs one osascript instead of one per event.
local changeVolume = ui.batch_scroll(0.08, function(total)
    local delta = math.floor(math.abs(total) + 0.5) * (total < 0 and -1 or 1)
    if delta == 0 then return end
    sbar.exec('osascript -e "set volume output volume (output volume of (get volume settings) + ' .. delta .. ')"')
end)

local function clearDevices()
    for _, item in ipairs(deviceItems) do sbar.remove(item.name) end
    deviceItems = {}
end

-- system_profiler takes a few seconds, so levels are cached in the
-- background (at load and after each popup render) and shown on the next open.
local function fetchAirpodsBattery()
    sbar.exec("system_profiler SPBluetoothDataType 2>/dev/null", function(output)
        output = output or ""
        local parts = {}
        local left = output:match("Left Battery Level: (%d+)%%")
        local right = output:match("Right Battery Level: (%d+)%%")
        local case_level = output:match("Case Battery Level: (%d+)%%")
        if left then parts[#parts + 1] = "L " .. left .. "%" end
        if right then parts[#parts + 1] = "R " .. right .. "%" end
        if case_level then parts[#parts + 1] = "Case " .. case_level .. "%" end
        airpods_battery = #parts > 0 and table.concat(parts, "   ") or nil
    end)
end

local function renderDevicePopup(mode)
    if mode ~= "left" then return end

    sbar.exec("SwitchAudioSource -t output -c; echo '@@'; SwitchAudioSource -a -t output", function(output)
        local current, available = output:match("^(.-)@@\n(.*)$")
        if not current then return end
        current = shell.trim(current)

        -- Active output first, then the rest in their original order.
        local devices = {}
        if current ~= "" then devices[1] = current end
        for device in available:gmatch("[^\r\n]+") do
            if device ~= current then devices[#devices + 1] = device end
        end

        clearDevices()

        for counter, device in ipairs(devices) do
            local item = sbar.add("item", constants.items.VOLUME .. ".device." .. counter, {
                position = popup_position,
                align = "left",
                icon = { drawing = false, padding_left = 0, padding_right = 0 },
                label = {
                    string = device,
                    width = settings.dimens.graphics.popup.width - 2 * settings.dimens.graphics.popup.row_padding,
                    color = device == current and settings.colors.white or settings.colors.with_alpha(settings.colors.white, settings.colors.alpha.dim),
                    font = { style = device == current and settings.fonts.styles.bold or settings.fonts.styles.regular },
                    padding_left = 0,
                    padding_right = 0,
                },
                padding_left = settings.dimens.graphics.popup.row_padding,
                padding_right = settings.dimens.graphics.popup.row_padding,
            })

            item:subscribe("mouse.clicked", function()
                sbar.exec("SwitchAudioSource -s " .. shell.quote(device), function()
                    renderDevicePopup("left")
                end)
            end)

            deviceItems[#deviceItems + 1] = item

            -- Battery levels directly below the AirPods row.
            if device:lower():find("airpods", 1, true) and airpods_battery then
                local battery_item = sbar.add("item", constants.items.VOLUME .. ".device.airpods_battery", {
                    position = popup_position,
                    align = "left",
                    icon = { drawing = false, padding_left = 0, padding_right = 0 },
                    label = {
                        string = airpods_battery,
                        width = settings.dimens.graphics.popup.width - 2 * settings.dimens.graphics.popup.row_padding,
                        color = settings.colors.with_alpha(settings.colors.white, settings.colors.alpha.dim),
                        font = { size = settings.dimens.graphics.popup.row_font },
                        padding_left = 0,
                        padding_right = 0,
                    },
                    padding_left = settings.dimens.graphics.popup.row_padding + 10,
                    padding_right = settings.dimens.graphics.popup.row_padding,
                })
                deviceItems[#deviceItems + 1] = battery_item
            end
        end

        fetchAirpodsBattery()
    end)
end

-- == Events ==
volumeValue:subscribe("volume_change", onVolumeChange)

ui.attach_interactions(volumeValue.name, {
    bracket_name = volumeHeader.name,
    click_item = volumeHeader.name,
    right_popup = false,
    on_render_popup = renderDevicePopup,
    on_right_click = function()
        sbar.exec("open 'x-apple.systempreferences:com.apple.Sound-Settings.extension'")
    end,
    on_clear_popup = clearDevices,
})

volumeValue:subscribe("mouse.scrolled", changeVolume)

-- == Init ==
-- sketchybar only reports changes, so read the starting volume once.
sbar.exec("osascript -e 'output volume of (get volume settings)'", function(output)
    local volume = tonumber(output)
    if volume then showVolume(volume) end
end)

fetchAirpodsBattery()
