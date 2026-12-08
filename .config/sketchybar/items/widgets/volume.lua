-- Volume widget: icon + percent on change, slider and output-device list in the popup, scroll to adjust.

-- == Modules ==
local constants = require("constants")
local settings = require("config.settings")
local ui = require("config.ui")
local shell = require("util.shell")

-- == State ==
local deviceItems = {}

-- == Helpers ==
local function getVolumeIcon(volume)
    local icon = settings.icons.text.volume
    if volume > 60 then return icon._100 end
    if volume > 30 then return icon._66 end
    if volume > 10 then return icon._33 end
    if volume > 0 then return icon._10 end
    return icon._0
end

-- == Items ==
local volumeValue = sbar.add("item", constants.items.VOLUME .. ".value", {
    position = "right",
    icon = {
        font = { size = 14.0 },
        color = settings.colors.vol,
        width = 38,
        align = "center",
    },
    label = {
        string = "??%",
        width = 0,
        color = settings.colors.vol,
        padding_left = 0,
        padding_right = 12,
    },
    padding_right = settings.dimens.padding.spacing,
    background = {
        drawing = true,
        border_color = settings.colors.vol,
    },
    padding_left = 9,
})

local volumeBracket = sbar.add("bracket", constants.items.VOLUME .. ".bracket", { volumeValue.name }, {
    popup = ui.popup_style(settings.colors.vol),
})

local volumeSlider = sbar.add("slider", constants.items.VOLUME .. ".slider", 250, {
    position = "popup." .. volumeBracket.name,
    slider = { highlight_color = settings.colors.vol },
    drawing = false,
    click_script = 'osascript -e "set volume output volume $PERCENTAGE"',
})

-- == Actions ==
local flashLabel = ui.label_flash(volumeValue)

local function showVolume(volume)
    volumeSlider:set({ slider = { percentage = volume } })

    volumeValue:set({
        icon = getVolumeIcon(volume),
        label = {
            string = volume .. "%",
            width = ui.startup_label_width(),
        },
    })

    flashLabel()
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

local function renderDevicePopup(mode)
    if mode ~= "left" then return end

    sbar.exec("SwitchAudioSource -t output -c; echo '@@'; SwitchAudioSource -a -t output", function(output)
        local current, available = output:match("^(.-)@@\n(.*)$")
        if not current then return end
        current = shell.trim(current)

        clearDevices()

        local counter = 0
        for device in available:gmatch("[^\r\n]+") do
            local item = sbar.add("item", constants.items.VOLUME .. ".device." .. counter, {
                position = "popup." .. volumeBracket.name,
                align = "center",
                label = {
                    string = device,
                    color = device == current and settings.colors.white or settings.colors.dirty_white,
                },
            })

            item:subscribe("mouse.clicked", function()
                sbar.exec("SwitchAudioSource -s " .. shell.quote(device), function()
                    for _, other in ipairs(deviceItems) do
                        other:set({ label = { color = settings.colors.dirty_white } })
                    end
                    item:set({ label = { color = settings.colors.white } })
                end)
            end)

            deviceItems[#deviceItems + 1] = item
            counter = counter + 1
        end

        volumeSlider:set({ drawing = true })
    end)
end

-- == Events ==
volumeValue:subscribe("volume_change", onVolumeChange)

ui.attach_interactions(volumeValue.name, settings.colors.vol, {
    bracket_name = volumeBracket.name,
    right_popup = false,
    on_render_popup = renderDevicePopup,
    on_right_click = function()
        sbar.exec("open 'x-apple.systempreferences:com.apple.Sound-Settings.extension'")
    end,
    on_clear_popup = function()
        volumeSlider:set({ drawing = false })
        clearDevices()
    end,
})

volumeValue:subscribe("mouse.scrolled", changeVolume)

-- == Init ==
-- sketchybar only reports changes, so read the starting volume once.
sbar.exec("osascript -e 'output volume of (get volume settings)'", function(output)
    local volume = tonumber(output)
    if volume then showVolume(volume) end
end)
