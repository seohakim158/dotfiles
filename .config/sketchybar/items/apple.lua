-- Apple menu icon. Starts/stops the sketchybar-toggle helper when the macOS menu bar shows/hides.

local settings = require("config.settings")

local apple = sbar.add("item", "apple", {
    click_script = "$CONFIG_DIR/helpers/menus/bin/menus -s 0",
    padding_right = -20,
    icon = {
        string = settings.icons.text.apple,
        color = settings.colors.acc1,
        font = { size = 15.0 },
    },
    label = { drawing = false },
    background = { drawing = false },
})

apple:subscribe("menu_bar_shown", function(env)
    if env.mode == "1" then
        sbar.exec("sketchybar-toggle &")
    else
        sbar.exec("pkill -x sketchybar-toggle")
    end
end)
