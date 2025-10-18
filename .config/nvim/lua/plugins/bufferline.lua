return {
    "akinsho/bufferline.nvim",
    version = "*",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    event = "VeryLazy",
    opts = {
        options = {
            diagnostics = "nvim_lsp",
            offsets = {
                { filetype = "neo-tree", text = "Explorer", separator = true, text_align = "left" },
            },
            separator_style = "slant",
        },
    },
}
