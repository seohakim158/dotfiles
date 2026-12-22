local settings = require("config.settings")

sbar.bar({
    topmost = "on",
    height = settings.dimens.graphics.bar.height,
    color = settings.colors.transparent,
    padding_right = settings.dimens.container.padding,
    padding_left = settings.dimens.container.padding,
})
