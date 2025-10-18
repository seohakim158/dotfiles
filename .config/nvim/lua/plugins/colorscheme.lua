-- lua/plugins/colorscheme.lua
return {
    {
        "folke/tokyonight.nvim",
        lazy = false,
        priority = 1000,
        opts = {
            style = "night",
            transparent = false,
            styles = { comments = { italic = false }, keywords = { italic = false } },
        },
    },
    {
        "ellisonleao/gruvbox.nvim",
        lazy = false,
        priority = 900,
    },
    {
        "catppuccin/nvim",
        name = "catppuccin",
        lazy = false,
        priority = 950,
    },
    -- you can add more if you like
}
