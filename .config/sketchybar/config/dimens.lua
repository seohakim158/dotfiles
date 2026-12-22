local padding <const> = {
    icon = 10,
    label = 10,
    popup = 3,
    half = 5, -- inner spacing of multi-item containers (half of the container gap)
}

local graphics <const> = {
    bar = {
        height = 38,
    },
    background = {
        height = 30,
        corner_radius = 0,
    },
    popup = {
        width = 250,
        height = 30,
        windows_width = 1600,
        windows_row_height = 36,
        row_icon_width = 80,
        row_padding = 10,
        header_font = 12.0,
        row_font = 11.0,
    },
    blur_radius = 12,
}

local text <const> = {
    icon = 15.0,
    label = 12.0,
    app_icon = 12.0,     -- front app icon
    ws_icon = 11.0,      -- app icons in a workspace label
    ws_icon_offset = -1, -- nudges the taller app glyphs down onto the number's line
}

-- System stats as vertical bars: one bar per stat (two for network: up, down),
-- height proportional to the value, bottom-aligned in the container.
local stats <const> = {
    bar_width = 10,
    inner_gap = 2,                -- gap between the two network bars
    network_cap_kbps = 102400,    -- 100 MB/s, the top of the network log scale
}

-- Dark square containers that group the bar sections.
local container <const> = {
    height = 26,
    padding = 10,      -- space between content and container edge
    gap = 10,          -- space between two containers
    header_font = 10.0,
}

return {
    padding = padding,
    graphics = graphics,
    text = text,
    stats = stats,
    container = container,
}
