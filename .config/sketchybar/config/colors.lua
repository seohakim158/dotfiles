-- Monochrome palette: white text and icons, dark gray surfaces.
local colors <const> = {
    black = 0xff000000,
    white = 0xffffffff,
    transparent = 0x00000000,

    container = 0xff333333,
    popup = { bg = 0xff333333 },

    -- Opacity used for de-emphasised states.
    alpha = {
        dim = 0.5,       -- unselected app, disconnected wifi, inactive device
        inactive = 0.55, -- unfocused workspace
    },

    with_alpha = function(color, alpha)
        if alpha > 1.0 or alpha < 0.0 then return color end
        return (color & 0x00ffffff) | (math.floor(alpha * 255.0) << 24)
    end,
}

return colors
