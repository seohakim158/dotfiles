-- Input source widget (ABC / Korean): click to switch layouts; label slides out briefly on change.

-- == Modules ==
local settings = require("config.settings")
local ui = require("config.ui")

-- == Config ==
local im_select = "/opt/homebrew/bin/im-select"
local abc_source = "com.apple.keylayout.ABC"
local korean_source = "com.apple.inputmethod.Korean.2SetKorean"

-- == State ==
local last_icon = nil
local busy = false
local initialised = false
local arrowMode = false

-- == Items ==
local inputSource = sbar.add("item", "input_source", {
    position = "right",
    icon = { string = "A", width = 38, align = "center", color = settings.colors.ipt },
    label = { string = "ABC", width = 0, color = settings.colors.ipt, padding_left = 0, padding_right = 14 },
    padding_right = settings.dimens.padding.spacing,
    background = {
        drawing = true,
        border_color = settings.colors.ipt,
        color = settings.colors.with_alpha(settings.colors.ipt, 0.0),
    },
})

-- == Actions ==
local flashLabel = ui.label_flash(inputSource)

-- Asks im-select which layout is active (in the background) and updates the widget.
-- announce = slide the label out even when the layout did not change.
local function updateInputSource(announce)
    sbar.exec(im_select, function(output)
        local korean = (output or ""):find("Korean", 1, true) ~= nil
        local icon = (korean and "한" or "A") .. (arrowMode and "*" or "")

        if icon ~= last_icon then
            last_icon = icon
            inputSource:set({
                icon = { string = icon, y_offset = korean and -2 or 0 },
                label = { string = korean and "Korean" or "ABC" },
            })
            if initialised then flashLabel() end
        elseif announce then
            flashLabel()
        end
        initialised = true
    end)
end

local function onLeftClick()
    if busy then return end
    busy = true

    inputSource:set({ background = { color = settings.colors.with_alpha(settings.colors.ipt, 0.2) } })

    sbar.exec(im_select, function(output)
        local korean = (output or ""):find("Korean", 1, true) ~= nil
        sbar.exec(im_select .. " " .. (korean and abc_source or korean_source), function()
            updateInputSource(true)
            inputSource:set({ background = { color = settings.colors.with_alpha(settings.colors.ipt, 0.0) } })
            busy = false
        end)
    end)
end

-- == Events ==
ui.expand_label_on_hover(inputSource)

inputSource:subscribe("mouse.entered", function()
    if not busy then updateInputSource() end
end)

inputSource:subscribe("mouse.clicked", function(env)
    if env.BUTTON ~= "right" then onLeftClick() end
end)

inputSource:subscribe("arrow_mode_changed", function(env)
    arrowMode = (env.mode == "1")
    last_icon = nil
    updateInputSource()
end)

inputSource:subscribe({ "front_app_switched", "input_source_update" }, function()
    if not busy then updateInputSource() end
end)

-- == Init ==
updateInputSource()
