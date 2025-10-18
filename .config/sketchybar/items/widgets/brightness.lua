local constants = require("constants")
local settings = require("config.settings")
local hideLabelVersion = 0
local labelExpanded = false

local brightnessValue = sbar.add("item", constants.items.BRIGHTNESS .. ".value", {
    position = "right",
    icon = {
        string = settings.icons.text.brightness._100,
        font = { size = 14.0 },
        color = settings.colors.brg,
        width = 38,
        align = "center",
    },
    label = {
        string = "??%",
        width = 0,
        color = settings.colors.brg,
        padding_left = 0,
        padding_right = 7 + 5, --HARD CODED
    },
    padding_right = settings.dimens.padding.spacing,
    background = {
        drawing = true,
        height = 28,
        border_color = settings.colors.brg,
    },
})

local brightnessBracket = sbar.add("bracket", constants.items.BRIGHTNESS .. ".bracket", { brightnessValue.name }, {
    popup = {
        align = "center",
        background = {
            color = settings.colors.with_alpha(settings.colors.popup.bg, 0.0),
            border_color = settings.colors.brg,
        },
    },
})

local brightnessSlider = sbar.add("slider", constants.items.BRIGHTNESS .. ".slider", 250, {
    position = "popup." .. brightnessBracket.name,
    drawing = false,
})

local function getBrightnessIcon(percent)
    if percent < 33 then
        return settings.icons.text.brightness._33
    elseif percent < 66 then
        return settings.icons.text.brightness._66
    else
        return settings.icons.text.brightness._100
    end
end

local function updateBrightness()
    sbar.exec("/Users/davidseohakim/.local/bin/lunar get brightness | grep 'brightness:' | grep -o '[0-9]\\+'",
        function(output)
            local percent = tonumber(output)
            if percent then
                local iconChar = getBrightnessIcon(percent)

                brightnessSlider:set({ slider = { percentage = percent } })
                brightnessValue:set({
                    icon = { string = iconChar },
                    label = { string = percent .. "%", padding_right = 8 },
                })

                if not labelExpanded then
                    labelExpanded = true
                    sbar.animate("tanh", 15, function()
                        brightnessValue:set({ label = { width = "dynamic" } })
                    end)
                end

                hideLabelVersion = hideLabelVersion + 1
                local myVersion = hideLabelVersion

                sbar.delay(1, function()
                    if myVersion == hideLabelVersion then
                        sbar.animate("tanh", 15, function()
                            brightnessValue:set({ label = { width = 0 } })
                        end)
                        labelExpanded = false
                    end
                end)
            else
                brightnessValue:set({
                    icon = { string = settings.icons.text.brightness._100 },
                    label = { string = "??%" }
                })
            end
        end
    )
end

local function toggleBrightnessPopup(env)
    local shouldDraw = brightnessBracket:query().popup.drawing == "off"
    if shouldDraw then
        brightnessBracket:set({ popup = { drawing = true } })
        brightnessSlider:set({ drawing = true })
        sbar.animate("tanh", 15, function()
            brightnessBracket:set({ popup = { background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 1.0) } } })
        end)
    else
        sbar.animate("tanh", 15, function()
            brightnessBracket:set({ popup = { background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 0.0) } } })
        end)
        sbar.delay(0.2, function()
            brightnessBracket:set({ popup = { drawing = false } })
        end)
        brightnessSlider:set({ drawing = false })
    end
end

local function changeBrightness(env)
    local delta = env.SCROLL_DELTA
    sbar.exec("/Users/davidseohakim/.local/bin/lunar get brightness | grep 'brightness:' | grep -o '[0-9]\\+'",
        function(output)
            local current = tonumber(output)
            if current then
                local new = math.min(100, math.max(0, current + delta))
                sbar.exec("/Users/davidseohakim/.local/bin/lunar set brightness " .. new)
                updateBrightness()
            end
        end)
end

brightnessValue:subscribe("brightness_changed", updateBrightness)
brightnessValue:subscribe("mouse.clicked", toggleBrightnessPopup)
brightnessValue:subscribe("mouse.scrolled", changeBrightness)
brightnessSlider:subscribe("mouse.clicked", function(env)
    local percentage = env.PERCENTAGE
    sbar.exec("/Users/davidseohakim/.local/bin/lunar set brightness " .. percentage)
    sbar.delay(0.1, function()
        brightnessSlider:set({ slider = { percentage = percentage } })
    end)
end)

brightnessValue:subscribe("mouse.entered", function()
    sbar.exec("/Users/davidseohakim/.local/bin/lunar get brightness | grep 'brightness:' | grep -o '[0-9]\\+'",
        function(output)
            local percent = tonumber(output)
            if percent then
                brightnessValue:set({
                    label = {
                        string = percent .. "%",
                    },
                })
            end
        end)

    sbar.animate("tanh", 15, function()
        brightnessValue:set({
            -- icon = { color = settings.colors.black },
            label = {
                -- color = settings.colors.black,
                width = "dynamic",
            },
            -- background = { color = settings.colors.with_alpha(settings.colors.dirty_white, 1.0) }
        })
    end)
end)

brightnessValue:subscribe("mouse.exited", function()
    local popup = brightnessBracket:query().popup.drawing == "on"

    local bgColor
    if popup then
        bgColor = settings.colors.with_alpha(settings.colors.brg, 0.5)
    else
        bgColor = settings.colors.with_alpha(settings.colors.brg, 0)
    end

    sbar.animate("tanh", 15, function()
        brightnessValue:set({
            background = { color = bgColor },
            -- icon = { color = settings.colors.brg },
            -- label = { color = settings.colors.brg, width = 0 },
            label = { width = 0 },
        })
    end)
end)

brightnessValue:subscribe("popup_escape", function()
    sbar.animate("tanh", 15, function()
        brightnessValue:set({
            -- icon = { color = settings.colors.brg },
            label = { width = 0 },
            background = { color = settings.colors.with_alpha(settings.colors.brg, 0.0) },
        })
        brightnessBracket:set({
            popup = { background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 0.0) } }
        })
    end)
    sbar.delay(0.2, function()
        brightnessBracket:set({ popup = { drawing = false } })
    end)
end)
