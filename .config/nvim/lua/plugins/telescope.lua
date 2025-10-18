return {
    "nvim-telescope/telescope.nvim",
    dependencies = {
        "nvim-lua/plenary.nvim",
        "nvim-tree/nvim-web-devicons",
        { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
    },
    cmd = "Telescope",
    opts = function()
        local actions = require("telescope.actions")
        return {
            defaults = {
                prompt_prefix = "   ",
                selection_caret = "❯ ",
                path_display = { "smart" },
                mappings = {
                    i = {
                        ["<C-j>"] = actions.move_selection_next,
                        ["<C-k>"] = actions.move_selection_previous,
                        ["<Esc>"] = actions.close,
                    },
                },
            },
            pickers = {
                find_files = { hidden = true },
                live_grep = { additional_args = function() return { "--hidden" } end },
            },
            extensions = { fzf = { case_mode = "smart_case" } },
        }
    end,
    config = function(_, opts)
        local t = require("telescope")
        t.setup(opts)
        pcall(t.load_extension, "fzf")
    end,
}
