local dimens <const> = require("config.dimens")

local app_icon <const> = "sketchybar-app-font"

return {
    text = "SpaceMono Nerd Font",
    app_icon = app_icon,
    icons = function(size)
        return app_icon .. ":Regular:" .. (size or dimens.text.icon)
    end,
    styles = {
        regular = "Regular",
        bold = "Bold",
    },
}
