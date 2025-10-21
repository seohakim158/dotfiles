local base_colors = {
    0xfff5e0dc, -- rosewater
    0xfff2cdcd, -- flamingo
    0xfff5c2e7, -- pink
    0xffcba6f7, -- mauve
    0xfff38ba8, -- red
    0xffeba0ac, -- maroon
    0xfffab387, -- peach
    0xfff9e2af, -- yellow
    0xffa6e3a1, -- green
    0xff94e2d5, -- teal
    0xff89b4fa, -- sky blue
    0xff74c7ec, -- sapphire
    0xffb4befe, -- lavender
    0xffb8c0e0, -- blue-gray
    0xffcdd6f4, -- snow-white
    0xffe0af68, -- gold
    0xfff5e0dc, -- light rose
    0xfff2cdcd, -- light flamingo
}

-- local function shuffle(tbl)
--     for i = #tbl, 2, -1 do
--         local j = math.random(i)
--         tbl[i], tbl[j] = tbl[j], tbl[i]
--     end
-- end

-- math.randomseed(os.time())
-- shuffle(base_colors)

local colors <const> = {
    black = 0xff000000,
    white = 0xffffffff,
    red = 0xfff38ba8,
    rosewater = 0xfff5e0dc,
    orange = 0xfffab387,
    yellow = 0xfff9e2af,
    green = 0xffa6e3a1,
    cyan = 0xff94e2d5,
    blue = 0xff4a77d4,
    purple = 0xffcba6f7,
    magenta = 0xfff5c2e7,
    other_purple = 0xff8839ef,
    grey = 0xff8e8e8e,
    dirty_white = 0xffbac2de,
    dark_grey = 0xff313244,
    transparent = 0x00000000,

    clk = base_colors[1],
    bat = base_colors[2],
    wfi = base_colors[3],
    vol = base_colors[4],
    arp = base_colors[5],
    brg = base_colors[6],
    ipt = base_colors[7],
    evt = base_colors[8],
    rmd = base_colors[9],
    wtr = base_colors[10],

    -- clk = 0xFFCCE5FF,
    -- bat = 0xFFB3DAFF,
    -- wfi = 0xFF99CEFF,
    -- vol = 0xFF80C2FF,
    -- arp = 0xFF66B5FF,
    -- brg = 0xFF4DA9FF,
    -- ipt = 0xFF339DFF,
    -- evt = 0xFF1A90FF,
    -- rmd = 0xFF0084FF,
    -- wtr = 0xFF0077EB,

    bar = {
        bg = 0x00000000,
        border = 0x00000000,
    },
    popup = {
        bg = 0xaa9798a5,
        border = 0xff2c2e34,
        text = 0xff000000,
    },
    slider = {
        bg = 0xf1151320,
        border = 0xff2c2e34,
    },
    bg1 = 0x00000000,
    bg2 = 0x00000000,

    with_alpha = function(color, alpha)
        if alpha > 1.0 or alpha < 0.0 then return color end
        return (color & 0x00ffffff) | (math.floor(alpha * 255.0) << 24)
    end,
}

return colors
