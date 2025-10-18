local settings = require("config.settings")

sbar.bar({
    topmost = "on",
    height = 38,
    color = 0x00000000,
    shadow = true,
    padding_right = 7,
    padding = 0,
    padding_left = 7,
    margin = 0,
    corner_radius = 0,
    y_offset = settings.dimens.graphics.bar.offset,
    blur_radius = settings.dimens.graphics.blur_radius,
    border_width = 0,
})
