-- lua/plugins/inspire.lua
return {
    "RileyGabrielson/inspire.nvim",
    event = "VimEnter",
    opts = {},
    config = function(_, opts)
        require("inspire").setup(opts or {})
    end,
}
