local settings = require("config.settings")

sbar.bar({
    topmost = "on",
    height = settings.dimens.graphics.bar.height,
    color = settings.colors.transparent,
    padding_right = settings.dimens.container.padding,
    padding_left = settings.dimens.container.padding,
    -- Real notch width of the built-in display is 208pt; SketchyBar defaults to
    -- 200 and the leftmost 'e' item then starts 1pt from the notch edge. Keep a
    -- few points of margin on each side. Only applied on displays with a notch.
    -- Re-measure if display scaling changes:
    --   NSScreen.auxiliaryTopLeftArea/RightArea -> frame.width - left - right
    notch_width = 220,
})
