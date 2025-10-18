local constants = require("constants")
local settings = require("config.settings")

local inputSource = sbar.add("item", "input_source", {
    position = "right",
    icon = {
        string = "A",
        width = 38,
        align = "center",
        color = settings.colors.ipt,
    },
    label = {
        string = "Loading",
        width = 0,
        color = settings.colors.ipt,
        padding_left = 0,
        padding_right = 7 + 7, --HARD CODED
    },
    padding_right = settings.dimens.padding.spacing,
    background = {
        drawing = true,
        height = 28,
        border_color = settings.colors.ipt,
    },
})

local last_icon = nil
local last_label = nil
local busy = false
local hideLabelVersion = 0
local labelExpanded = false
local firstUpdate = true

local function getInputSource()
    local handle = io.popen("/opt/homebrew/bin/im-select")
    local result = handle and handle:read("*a") or ""
    if handle then handle:close() end
    result = result:gsub("%s+", "")
    return result
end

local function updateInputSource()
    local result = getInputSource()

    local icon, label, offset = "A", "ABC", 0
    if result:find("Korean") then
        icon, label, offset = "한", "Korean", -2
    end

    if icon ~= last_icon or label ~= last_label then
        last_icon = icon
        last_label = label

        inputSource:set({
            icon = { string = icon, y_offset = offset },
            label = { string = label },
        })

        if not firstUpdate then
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

        firstUpdate = false
    end
end

inputSource:subscribe("mouse.entered", function()
    if busy then return end
    sbar.animate("tanh", 15, function()
        inputSource:set({
            -- icon = { color = settings.colors.black },
            -- label = { color = settings.colors.black, width = "dynamic" },
            label = { width = "dynamic" },
            -- background = { color = settings.colors.with_alpha(settings.colors.dirty_white, 1.0) },
        })
    end)
end)

inputSource:subscribe("mouse.exited", function()
    if busy then return end
    sbar.animate("tanh", 15, function()
        inputSource:set({
            -- icon = { color = settings.colors.ipt },
            -- label = { color = settings.colors.ipt, width = 0 },
            label = { width = 0 },
            -- background = { color = settings.colors.with_alpha(settings.colors.dirty_white, 0.0) },
        })
    end)
end)

inputSource:subscribe({ "front_app_switched", "input_source_update" }, function()
    if not busy then updateInputSource() end
end)

inputSource:subscribe("mouse.clicked", function()
    if busy then return end
    busy = true

    sbar.exec("osascript -e 'tell application \"System Events\" to key code 49 using control down'")

    sbar.animate("tanh", 15, function()
        inputSource:set({ label = { width = 0 } })
    end)

    sbar.delay(0.3, function()
        last_icon, last_label = nil, nil
        updateInputSource()
        busy = false
    end)
end)

updateInputSource()
