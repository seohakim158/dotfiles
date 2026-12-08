-- acc1 --> used for slider, apple, front apps (selected), geek, themes, spaces (selected)
-- acc2 --> used for apple (hover), front apps (not-selected), geek (hover), spaces (not-selected)
-- acc3 --> used for spaces (non-focused, hover)
-- clk ~ ghb --> gradient of colours
-- gra1 --> red
-- gra2 --> yellow
-- gra3 --> green
-- gra4 --> blue

local blur = {
    clk  = 0xff0a0e11,
    bat  = 0xff485c61,
    wfi  = 0xff183038,
    vol  = 0xff3f1f10,
    arp  = 0xff7b3110,
    brg  = 0xffa74410,
    ipt  = 0xff84847f,
    evt  = 0xffb8ae9c,
    rmd  = 0xff18423a,
    wtr  = 0xff26343a,
    ghb  = 0xff0a0e11,
    acc1 = 0xffa74410,
    acc2 = 0xff485c61,
    acc3 = 0xff84847f,
    gra1 = 0xff7b3110,
    gra2 = 0xffa74410,
    gra3 = 0xffb8ae9c,
    gra4 = 0xff485c61,
}

local tahoe = {
    clk = 0xffa78bfa,
    bat = 0xff8b8ff8,
    wfi = 0xff7397f7,
    vol = 0xff5fa0f5,
    arp = 0xff4c9ff0,
    brg = 0xff3d98eb,
    ipt = 0xff338ee4,
    evt = 0xff2b83dc,
    rmd = 0xff2678d3,
    wtr = 0xff216dc9,
    ghb = 0xff1c62bf,
    acc1 = 0xffd8d9ff,
    acc2 = 0xff96a3ff,
    acc3 = 0xffb9c2ff,
    gra1 = 0xffc98fa0,
    gra2 = 0xffc9b38f,
    gra3 = 0xff8fc99f,
    gra4 = 0xff8fafc9,
}


local waves = {
    clk = 0xff98cdf5,
    bat = 0xff8bc3ef,
    wfi = 0xff7db9e8,
    vol = 0xff6faee1,
    arp = 0xff62a3db,
    brg = 0xff5599d5,
    ipt = 0xff478fce,
    evt = 0xff3a84c8,
    rmd = 0xff2d7ac1,
    wtr = 0xff2070bb,
    ghb = 0xff2070bb,
    acc1 = 0xff98cdf5,
    acc2 = 0xff7db9e8,
    acc3 = 0xff9983b2,
    gra1 = 0xff8bc3ef,
    gra2 = 0xff6faee1,
    gra3 = 0xff5599d5,
    gra4 = 0xff3a84c8,
}

local catppuccin = {
    clk = 0xFFB7E0FF,
    bat = 0xFFC0DAFF,
    wfi = 0xFFC9D4FF,
    vol = 0xFFD2CEFF,
    arp = 0xFFDCC8FF,
    brg = 0xFFE5C2FF,
    ipt = 0xFFEEBCFF,
    evt = 0xFFF8B6FF,
    rmd = 0xFFFFB0FF,
    wtr = 0xFFB896D8,
    ghb = 0xFFB896D8,
    acc1 = 0xFFB7E0FF,
    acc2 = 0xFFB896D8,
    acc3 = 0xFFDCC8FF,
    gra1 = 0xFFC9D4FF,
    gra2 = 0xFFDCC8FF,
    gra3 = 0xFFEEBCFF,
    gra4 = 0xFFFFB0FF
}

local normal = {
    clk = 0xffed8796,
    bat = 0xfff5a97f,
    wfi = 0xffeed49f,
    vol = 0xffa6da95,
    arp = 0xff8bd5ca,
    brg = 0xff7dc4e4,
    ipt = 0xff8aadf4,
    evt = 0xffb7bdf8,
    rmd = 0xffc6a0f6,
    wtr = 0xfff5bde6,
    ghb = 0xffed8796,
    acc1 = 0xffffffff,
    acc2 = 0xff7b8194,
    acc3 = 0xff9aa1b6,
    gra1 = 0xffc47a86,
    gra2 = 0xffcdbb8b,
    gra3 = 0xff9fb8a3,
    gra4 = 0xff8aa1c1
}

local dull = {
    clk = 0xFFF5F5F5,
    bat = 0xFFEAEAEA,
    wfi = 0xFFDFDFDF,
    vol = 0xFFD4D4D4,
    arp = 0xFFC9C9C9,
    brg = 0xFFBEBEBE,
    ipt = 0xFFB3B3B3,
    evt = 0xFFA8A8A8,
    rmd = 0xFF9D9D9D,
    wtr = 0xFF929292,
    ghb = 0xFF929292,
    acc1 = 0xfff5f5f5,
    acc2 = 0xffb3b3b3,
    acc3 = 0xff929292,
    gra1 = 0xffdfdfdf,
    gra2 = 0xffc9c9c9,
    gra3 = 0xffb3b3b3,
    gra4 = 0xff9d9d9d
}

local themes <const> = {
    blur = blur,
    tahoe = tahoe,
    waves = waves,
    catppuccin = catppuccin,
    normal = normal,
    dull = dull,
}

-- The theme is chosen from the themes popup, which saves it to the state file.
local _, theme_name = require("config.state").read()
local theme = themes[theme_name] or normal

local colors <const> = {
    black = 0xff000000,
    white = 0xffffffff,
    orange = 0xfffab387,
    gray = 0xff8e8e8e,
    dirty_white = 0xffbac2de,
    transparent = 0x00000000,

    clk = theme.clk,
    bat = theme.bat,
    wfi = theme.wfi,
    vol = theme.vol,
    arp = theme.arp,
    brg = theme.brg,
    ipt = theme.ipt,
    evt = theme.evt,
    rmd = theme.rmd,
    wtr = theme.wtr,
    ghb = theme.ghb,
    acc1 = theme.acc1,
    acc2 = theme.acc2,
    acc3 = theme.acc3,
    gra1 = theme.gra1,
    gra2 = theme.gra2,
    gra3 = theme.gra3,
    gra4 = theme.gra4,

    popup = { bg = 0xAA5A5B6E },
    slider = { bg = 0xf1151320, border = 0xff000000 },

    with_alpha = function(color, alpha)
        if alpha > 1.0 or alpha < 0.0 then return color end
        return (color & 0x00ffffff) | (math.floor(alpha * 255.0) << 24)
    end,
}

return colors
