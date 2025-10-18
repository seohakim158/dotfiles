local bar_width = 1710
local fade_height = 38
local fade_image = os.getenv("HOME") .. "/.dotfiles/.config/fade_gradient.png"

sbar.add("item", "BAR_FADE", {
    position = "center",
    width = bar_width,
    background = {
        image = { string = fade_image, corner_radius = 0 },
        height = fade_height,
        drawing = true
    },
    icon = { drawing = false },
    label = { drawing = false }
})
