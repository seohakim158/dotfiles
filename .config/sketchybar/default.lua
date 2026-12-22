local settings = require("config.settings")

sbar.default({
    updates = "when_shown",
    icon = {
        font = {
            family = settings.fonts.text,
            style = settings.fonts.styles.regular,
            size = settings.dimens.text.icon,
        },
        color = settings.colors.white,
        padding_left = settings.dimens.padding.icon,
        padding_right = settings.dimens.padding.icon,
    },
    label = {
        font = {
            family = settings.fonts.text,
            style = settings.fonts.styles.regular,
            size = settings.dimens.text.label,
        },
        color = settings.colors.white,
        padding_left = settings.dimens.padding.label,
        padding_right = settings.dimens.padding.label,
    },
    background = {
        height = settings.dimens.graphics.background.height,
        corner_radius = settings.dimens.graphics.background.corner_radius,
    },
    popup = {
        y_offset = settings.dimens.padding.popup,
        align = "left",
        background = {
            border_width = 1,
            corner_radius = settings.dimens.graphics.background.corner_radius,
            color = settings.colors.popup.bg,
            padding_left = settings.dimens.padding.icon,
            padding_right = settings.dimens.padding.icon,
        },
        blur_radius = settings.dimens.graphics.blur_radius,
        height = settings.dimens.graphics.popup.height,
    },
})
