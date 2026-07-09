local settings = require("config.settings")

local inputSource = sbar.add("item", "input_source", {
    position = "right",
    icon = { string = "A", width = 38, align = "center", color = settings.colors.ipt },
    label = { string = "ABC", width = 0, color = settings.colors.ipt, padding_left = 0, padding_right = 14 },
    padding_right = settings.dimens.padding.spacing,
    background = { drawing = true, border_color = settings.colors.ipt },
})

local last_icon = nil
local busy = false
local hideLabelVersion = 0
local labelExpanded = false
local firstUpdate = true

local function isKorean()
    local handle = io.popen("/opt/homebrew/bin/im-select")
    local result = handle and handle:read("*a") or ""
    if handle then handle:close() end
    return result:gsub("%s+", ""):find("Korean") ~= nil
end

local function showLabel()
    if not labelExpanded then
        labelExpanded = true
        sbar.animate("tanh", 15, function()
            inputSource:set({ label = { width = "dynamic" } })
        end)
    end
    hideLabelVersion = hideLabelVersion + 1
    local myVersion = hideLabelVersion
    sbar.delay(1, function()
        if myVersion == hideLabelVersion and not busy then
            sbar.animate("tanh", 15, function()
                inputSource:set({ label = { width = 0 } })
            end)
            labelExpanded = false
        end
    end)
end

local function updateInputSource()
    local korean = isKorean()
    local icon = korean and "한" or "A"

    if icon ~= last_icon then
        last_icon = icon
        inputSource:set({
            icon = { string = icon, y_offset = korean and -2 or 0 },
            label = { string = korean and "Korean" or "ABC" },
        })
        if not firstUpdate then showLabel() end
        firstUpdate = false
    end
end

local function switchInputSource()
    local korean = isKorean()
    local target = korean
        and "com.apple.keylayout.ABC"
        or "com.apple.inputmethod.Korean.2SetKorean"
    sbar.exec("/opt/homebrew/bin/im-select " .. target)
end

inputSource:subscribe("mouse.entered", function()
    if busy then return end
    sbar.animate("tanh", 15, function()
        inputSource:set({ label = { width = "dynamic" } })
    end)
end)

inputSource:subscribe("mouse.exited", function()
    if busy then return end
    sbar.animate("tanh", 15, function()
        inputSource:set({ label = { width = 0 } })
    end)
end)

inputSource:subscribe({ "front_app_switched", "input_source_update" }, function()
    if not busy then updateInputSource() end
end)

inputSource:subscribe("mouse.clicked", function()
    if busy then return end
    busy = true
    sbar.animate("tanh", 15, function()
        inputSource:set({ label = { width = 0 } })
    end)
    switchInputSource()
    sbar.delay(0.3, function()
        last_icon = nil
        updateInputSource()
        busy = false
    end)
end)

updateInputSource()
