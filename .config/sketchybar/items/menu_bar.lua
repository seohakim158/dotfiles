-- Keeps the sketchybar-toggle helper in sync with the macOS menu bar visibility.
-- (Moved here from the apple item.)

-- == Items ==
local anchor = sbar.add("item", "MENU_BAR_ANCHOR", {
    position = "left",
    width = 0,
    icon = { drawing = false, padding_left = 0, padding_right = 0 },
    label = { drawing = false, padding_left = 0, padding_right = 0 },
    background = { drawing = false },
    padding_left = 0,
    padding_right = 0,
})

-- == Events ==
anchor:subscribe("menu_bar_shown", function(env)
    if env.mode == "1" then
        sbar.exec("sketchybar-toggle &")
    else
        sbar.exec("pkill -x sketchybar-toggle")
    end
end)
