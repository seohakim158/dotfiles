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
    acc1 = 0xFFB7E0FF,
    acc2 = 0xFFB896D8,
    acc3 = 0xFFDCC8FF,
    gra1 = 0xFFC9D4FF,
    gra2 = 0xFFDCC8FF,
    gra3 = 0xFFEEBCFF,
    gra4 = 0xFFFFB0FF
}

local normal = {
    clk = 0xfff38ba8,
    bat = 0xfffab387,
    wfi = 0xfff9e2af,
    vol = 0xffa6e3a1,
    arp = 0xff94e2d5,
    brg = 0xff4a77d4,
    ipt = 0xffcba6f7,
    evt = 0xfff5c2e7,
    rmd = 0xfff5e0dc,
    wtr = 0xff8839ef,
    acc1 = 0xffffffff,
    acc2 = 0xff8e8e8e,
    acc3 = 0xffbac2de,
    gra1 = 0xfff38ba8,
    gra2 = 0xfff9e2af,
    gra3 = 0xffa6e3a1,
    gra4 = 0xff4a77d4
}

local theme = catppuccin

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
    acc1 = theme.acc1,
    acc2 = theme.acc2,
    acc3 = theme.acc3,
    gra1 = theme.gra1,
    gra2 = theme.gra2,
    gra3 = theme.gra3,
    gra4 = theme.gra4,

    popup = { bg = 0xaa9798a5 },
    slider = { bg = 0xf1151320, border = 0xff000000 },

    with_alpha = function(color, alpha)
        if alpha > 1.0 or alpha < 0.0 then return color end
        return (color & 0x00ffffff) | (math.floor(alpha * 255.0) << 24)
    end,
}

return colors
