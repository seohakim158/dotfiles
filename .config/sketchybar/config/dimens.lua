local padding <const> = {
    icon = 10,
    label = 10,
    popup = 3,
    spacing = 7,
}

local graphics <const> = {
    bar = {
        height = 38,
        offset = 0,
    },
    background = {
        height = 30,
        corner_radius = 10,
        border_width = 0,
    },
    slider = {
        height = 20,
    },
    popup = {
        width = 200,
        height = 30,
    },
    blur_radius = 12,
}

local text <const> = {
    icon = 15.0,
    label = 12.0,
}

return {
    padding = padding,
    graphics = graphics,
    text = text,
}
