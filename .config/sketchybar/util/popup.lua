-- Rows for popups whose content is rebuilt every time they open (events).

local settings = require("config.settings")

local M = {}

-- parent: name of the item or bracket that owns the popup
-- opts: accent (header colour)
-- Every row is popup.width wide with row_padding on both sides and no extra
-- text padding, so text sits exactly row_padding from the popup edges.
function M.new(parent, opts)
    local position = "popup." .. parent
    local names = {}
    local self = {}

    local popup = settings.dimens.graphics.popup
    local row_width = popup.width - 2 * popup.row_padding

    function self.clear()
        for _, name in ipairs(names) do sbar.remove(name) end
        names = {}
    end

    function self.header(name, text)
        sbar.add("item", name, {
            position = position,
            icon = { drawing = false, padding_left = 0, padding_right = 0 },
            label = {
                string = text,
                color = opts.accent,
                font = { size = popup.header_font, style = settings.fonts.styles.bold },
                padding_left = 0,
                padding_right = 0,
                width = row_width,
            },
            padding_left = popup.row_padding,
            padding_right = popup.row_padding,
        })
        table.insert(names, name)
    end

    -- props: color, style (font style), on_click (function(env))
    function self.row(name, text, props)
        props = props or {}
        local item = sbar.add("item", name, {
            position = position,
            icon = { drawing = false, padding_left = 0, padding_right = 0 },
            label = {
                string = text,
                color = props.color or settings.colors.white,
                font = { size = popup.row_font, style = props.style or "Regular" },
                padding_left = 0,
                padding_right = 0,
                align = "left",
                width = row_width,
            },
            padding_left = popup.row_padding,
            padding_right = popup.row_padding,
        })
        if props.on_click then item:subscribe("mouse.clicked", props.on_click) end
        table.insert(names, name)
        return item
    end

    return self
end

return M
