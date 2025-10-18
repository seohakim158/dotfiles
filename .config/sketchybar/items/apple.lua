local settings = require("config.settings")

local apple = sbar.add("item", "apple", {
    icon = {
        string = settings.icons.text.apple,
        padding_left = 6,
        padding_right = 6,
        color = settings.colors.white,
        font = { size = 16.0 },
    },
    label = { drawing = false },
    padding_left = 3,
    padding_right = 0,
    click_script = "$CONFIG_DIR/items/menus/bin/menus -s 0"
})

local appleOpen = false
local appleHover = false

local function setAppleVisual()
    local alpha = 0.0
    local iconColor = settings.colors.white

    if appleHover then
        alpha = 1.0
        iconColor = settings.colors.black
    elseif appleOpen then
        alpha = 0.3
        iconColor = settings.colors.white
    end

    sbar.animate("tanh", 15, function()
        apple:set({
            icon = { color = iconColor },
            background = { color = settings.colors.with_alpha(settings.colors.dirty_white, alpha) }
        })
    end)
end

apple:subscribe("mouse.clicked", function()
    appleOpen = true
    setAppleVisual()
end)

apple:subscribe("mouse.entered", function()
    appleHover = true
    setAppleVisual()
end)

apple:subscribe("mouse.exited", function()
    appleHover = false
    setAppleVisual()
end)

sbar.add("event", "popup_escape")
local escapeWatcher = sbar.add("item", { drawing = false, updates = true })
escapeWatcher:subscribe("popup_escape", function()
    appleOpen = false
    setAppleVisual()
end)
