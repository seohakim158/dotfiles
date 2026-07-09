local settings = require("config.settings")

local apple = sbar.add("item", "apple", {
    padding_right = -32,
    icon = {
        string = settings.icons.text.apple,
        color = settings.colors.acc1,
        width = 40,
        y_offset = -1,
        font = { size = 15.0 },
    },
    label = { drawing = false },
    background = { drawing = true, border_color = settings.colors.acc1 },
    click_script = "$CONFIG_DIR/items/menus/bin/menus -s 0"
})

local appleOpen = false
local appleHover = false

local function setAppleVisual()
    local alpha = 0.0
    local iconColor = settings.colors.acc1

    if appleHover then
        alpha = 1.0
        iconColor = settings.colors.black
    elseif appleOpen then
        alpha = 0.3
        iconColor = settings.colors.acc1
    end

    sbar.animate("tanh", 15, function()
        apple:set({
            icon = { color = iconColor },
            background = { color = settings.colors.with_alpha(settings.colors.acc2, alpha) }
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

local escapeWatcher = sbar.add("item", { drawing = false, updates = true })
escapeWatcher:subscribe("popup_escape", function()
    appleOpen = false
    setAppleVisual()
end)
