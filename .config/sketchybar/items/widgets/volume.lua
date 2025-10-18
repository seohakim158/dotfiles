local constants = require("constants")
local settings = require("config.settings")

local currentAudioDevice = "None"
local hideLabelVersion = 0
local labelExpanded = false

local volumeValue = sbar.add("item", constants.items.VOLUME .. ".value", {
    position = "right",
    icon = {
        font = {
            size = 14.0,
        },
        color = settings.colors.vol,
        width = 38,
        align = "center",
    },
    label = {
        string = "??%",
        width = 0,
        color = settings.colors.vol,
        padding_left = 0,
        padding_right = 7 + 5, --HARD CODED
    },
    padding_right = settings.dimens.padding.spacing,
    background = {
        drawing = true,
        height = 28,
        border_color = settings.colors.vol,
    },
    padding_left = 9, --HARD CODED
})

local volumeBracket = sbar.add("bracket", constants.items.VOLUME .. ".bracket", { volumeValue.name }, {
    popup = {
        align = "center",
        background = {
            color = settings.colors.with_alpha(settings.colors.popup.bg, 0.0),
            border_color = settings.colors.vol,
        },
    },
})

local volumeSlider = sbar.add("slider", constants.items.VOLUME .. ".slider", 250, {
    position = "popup." .. volumeBracket.name,
    drawing = false,
    click_script = 'osascript -e "set volume output volume $PERCENTAGE"'
})

local firstUpdate = true

volumeValue:subscribe("volume_change", function(env)
    local icon = settings.icons.text.volume._0
    local volume = tonumber(env.INFO)

    sbar.exec("SwitchAudioSource -t output -c", function(result)
        if volume > 60 then
            icon = settings.icons.text.volume._100
        elseif volume > 30 then
            icon = settings.icons.text.volume._66
        elseif volume > 10 then
            icon = settings.icons.text.volume._33
        elseif volume > 0 then
            icon = settings.icons.text.volume._10
        end

        volumeSlider:set({ slider = { percentage = volume } })
        volumeValue:set({ icon = icon, label = { string = volume .. "%" } })

        if not firstUpdate then
            if not labelExpanded then
                labelExpanded = true
                sbar.animate("tanh", 15, function()
                    volumeValue:set({ label = { width = "dynamic" } })
                end)
            end

            hideLabelVersion = hideLabelVersion + 1
            local myVersion = hideLabelVersion

            sbar.delay(1, function()
                if myVersion == hideLabelVersion then
                    sbar.animate("tanh", 15, function()
                        volumeValue:set({ label = { width = 0 } })
                    end)
                    labelExpanded = false
                end
            end)
        end

        firstUpdate = false
    end)
end)

local function hideVolumeDetails()
    local drawing = volumeBracket:query().popup.drawing == "on"
    if not drawing then return end
    sbar.animate("tanh", 15, function()
        volumeBracket:set({ popup = { background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 0.0) } } })
    end)

    sbar.delay(0.2, function()
        volumeBracket:set({ popup = { drawing = false } })
    end)
    volumeSlider:set({ drawing = false })
    sbar.remove("/" .. constants.items.VOLUME .. ".device\\.*/")
end

local function toggleVolumeDetails(env)
    if env.BUTTON == "right" then
        sbar.exec("open 'x-apple.systempreferences:com.apple.Sound-Settings.extension'")
        return
    end

    local shouldDraw = volumeBracket:query().popup.drawing == "off"
    if shouldDraw then
        volumeBracket:set({ popup = { drawing = true } })
        sbar.animate("tanh", 15, function()
            volumeBracket:set({ popup = { background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 1.0) } } })
        end)

        sbar.exec("SwitchAudioSource -t output -c", function(result)
            currentAudioDevice = result:sub(1, -2)

            sbar.exec("SwitchAudioSource -a -t output", function(available)
                local current = currentAudioDevice
                local counter = 0

                for device in string.gmatch(available, '[^\r\n]+') do
                    local color = settings.colors.grey
                    if current == device then
                        color = settings.colors.white
                    end

                    sbar.add("item", constants.items.VOLUME .. ".device." .. counter, {
                        position = "popup." .. volumeBracket.name,
                        align = "center",
                        label = { string = device, color = color },
                        click_script = 'SwitchAudioSource -s "' ..
                            device ..
                            '" && sketchybar --set /' .. constants.items.VOLUME .. '.device\\.*/ label.color=' ..
                            settings.colors.grey .. ' --set $NAME label.color=' .. settings.colors.white

                    })
                    counter = counter + 1
                end
                volumeSlider:set({ drawing = true })
            end)
        end)
    else
        hideVolumeDetails()
    end
end

local function changeVolume(env)
    local delta = env.SCROLL_DELTA
    sbar.exec('osascript -e "set volume output volume (output volume of (get volume settings) + ' .. delta .. ')"')
end

volumeValue:subscribe("mouse.clicked", toggleVolumeDetails)
volumeValue:subscribe("mouse.scrolled", changeVolume)
-- volumeValue:subscribe("mouse.exited.global", hideVolumeDetails)

volumeValue:subscribe("mouse.entered", function(env)
    sbar.animate("tanh", 15, function()
        volumeValue:set({
            -- icon = { color = settings.colors.black },
            label = {
                -- color = settings.colors.black,
                width = "dynamic",
            },
            -- background = { color = settings.colors.with_alpha(settings.colors.dirty_white, 1.0) }
        })
    end)
end)

volumeValue:subscribe("mouse.exited", function()
    local popup = volumeBracket:query().popup.drawing == "on"

    local bgColor
    if popup then
        bgColor = settings.colors.with_alpha(settings.colors.vol, 0.5)
    else
        bgColor = settings.colors.with_alpha(settings.colors.vol, 0)
    end

    sbar.animate("tanh", 15, function()
        volumeValue:set({
            background = { color = bgColor },
            -- icon = { color = settings.colors.vol },
            -- label = { color = settings.colors.vol, width = 0 },
            label = { width = 0 },
        })
    end)
end)

volumeValue:subscribe("popup_escape", function()
    local popup_visible = volumeBracket:query().popup.drawing == "on"
    sbar.animate("tanh", 15, function()
        volumeValue:set({
            -- icon = { color = settings.colors.vol },
            label = { width = 0 },
            background = { color = settings.colors.with_alpha(settings.colors.vol, 0.0) },
        })
        volumeBracket:set({
            popup = { background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 0.0) } }
        })
    end)
    sbar.delay(0.2, function()
        volumeBracket:set({ popup = { drawing = false } })
    end)
end)
