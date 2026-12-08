local dimens <const> = require("config.dimens")

return {
    text = "SpaceMono Nerd Font",
    icons = function(size)
        return "sketchybar-app-font:Regular:" .. (size or dimens.text.icon)
    end,
    styles = {
        regular = "Regular",
        bold = "Bold",
    },
}
