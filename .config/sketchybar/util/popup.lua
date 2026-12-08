-- Rows for popups whose content is rebuilt every time they open (events, reminders, watchlist).

local settings = require("config.settings")

local M = {}

-- parent: name of the item or bracket that owns the popup
-- opts: accent (header colour), padding_left (row padding)
function M.new(parent, opts)
    local position = "popup." .. parent
    local names = {}
    local self = {}

    function self.clear()
        for _, name in ipairs(names) do sbar.remove(name) end
        names = {}
    end

    function self.header(name, text)
        sbar.add("item", name, {
            position = position,
            icon = { drawing = false },
            label = {
                string = text,
                color = opts.accent,
                font = { size = 12, style = "bold" },
                padding_left = opts.padding_left,
                padding_right = 15,
                width = 220,
            },
        })
        table.insert(names, name)
    end

    -- props: color, style (font style), on_click (function(env))
    function self.row(name, text, props)
        props = props or {}
        local item = sbar.add("item", name, {
            position = position,
            icon = { drawing = false },
            label = {
                string = text,
                color = props.color or settings.colors.white,
                font = { size = 11, style = props.style or "Regular" },
                padding_left = opts.padding_left,
                padding_right = 15,
                align = "left",
                width = "dynamic",
            },
        })
        if props.on_click then item:subscribe("mouse.clicked", props.on_click) end
        table.insert(names, name)
        return item
    end

    return self
end

return M
