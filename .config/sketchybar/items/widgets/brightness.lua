-- Brightness widget (via lunar): icon, percent label on change, slider popup, scroll to adjust.

-- == Modules ==
local constants = require("constants")
local settings = require("config.settings")
local ui = require("config.ui")

-- == Config ==
local lunar = os.getenv("HOME") .. "/.local/bin/lunar"
local get_brightness_cmd = lunar .. " get brightness | sed -n 's/.*brightness: *\\([0-9][0-9]*\\).*/\\1/p' | head -n 1"

-- == State ==
local current_percent = nil

-- == Helpers ==
local function getBrightnessIcon(percent)
    if percent < 33 then
        return settings.icons.text.brightness._33
    elseif percent < 66 then
        return settings.icons.text.brightness._66
    end
    return settings.icons.text.brightness._100
end

-- == Items ==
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
        padding_right = 8,
    },
    padding_right = settings.dimens.padding.spacing,
    background = {
        drawing = true,
        border_color = settings.colors.brg,
    },
})

local brightnessBracket = sbar.add("bracket", constants.items.BRIGHTNESS .. ".bracket", { brightnessValue.name }, {
    popup = ui.popup_style(settings.colors.brg),
})

local brightnessSlider = sbar.add("slider", constants.items.BRIGHTNESS .. ".slider", 250, {
    position = "popup." .. brightnessBracket.name,
    slider = { highlight_color = settings.colors.brg },
    click_script = lunar .. " set brightness $PERCENTAGE",
    drawing = false,
})

-- == Actions ==
local flashLabel = ui.label_flash(brightnessValue)

local function showBrightness(percent, flash)
    current_percent = percent

    brightnessSlider:set({ slider = { percentage = percent } })
    brightnessValue:set({
        icon = { string = getBrightnessIcon(percent) },
        label = {
            string = percent .. "%",
            width = flash and ui.startup_label_width() or nil,
        },
    })

    if flash then flashLabel() end
end

local function readBrightness(flash)
    sbar.exec(get_brightness_cmd, function(output)
        local percent = tonumber(output)
        if percent then
            showBrightness(percent, flash)
        elseif not current_percent then
            brightnessValue:set({ label = { string = "??%" } })
        end
    end)
end

-- Scroll steps are summed and applied to the last known value: one `lunar` call per burst, no read-back.
local changeBrightness = ui.batch_scroll(0.08, function(total)
    if not current_percent then return readBrightness(false) end

    local percent = math.min(100, math.max(0, current_percent + math.floor(total + 0.5)))
    if percent == current_percent then return end

    showBrightness(percent, true)
    sbar.exec(lunar .. " set brightness " .. percent)
end)

-- == Events ==
ui.attach_interactions(brightnessValue.name, settings.colors.brg, {
    bracket_name = brightnessBracket.name,

    -- Brightness can also change outside the bar, so refresh the number when it is about to be shown.
    on_hover = function() readBrightness(false) end,

    on_render_popup = function()
        brightnessSlider:set({ drawing = true })
    end,

    on_clear_popup = function()
        brightnessSlider:set({ drawing = false })
    end,
})

brightnessValue:subscribe("brightness_changed", function() readBrightness(true) end)
brightnessValue:subscribe("mouse.scrolled", changeBrightness)

-- == Init ==
readBrightness(true)
