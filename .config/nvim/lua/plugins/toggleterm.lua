return {
    "akinsho/toggleterm.nvim",
    version = "*",
    cmd = { "ToggleTerm", "TermExec" },
    opts = {
        size = 14,
        open_mapping = [[<leader>t]],
        direction = "float",
        float_opts = { border = "rounded" },
        shading_factor = 2,
    },
}
