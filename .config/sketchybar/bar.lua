local settings = require("config.settings")

sbar.bar({
    topmost = "on",
    height = settings.dimens.graphics.bar.height,
    color = settings.colors.transparent,
    shadow = true,
    padding_right = 7,
    padding_left = 7,
    y_offset = settings.dimens.graphics.bar.offset,
    blur_radius = settings.dimens.graphics.blur_radius,
})
