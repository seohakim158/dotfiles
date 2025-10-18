return {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
        preset = "modern",
        icons = { mappings = false }, -- no emojis
    },
    config = function(_, opts)
        local wk = require("which-key")
        wk.setup(opts)
        wk.add({
            { "<leader>f", group = "Find" },
            { "<leader>b", group = "Buffers" },
            { "<leader>g", group = "Git" },
            { "<leader>t", group = "Terminal" },
            -- { "<leader>c", group = "Code" },
            { "<leader>r", group = "Rename" },
            { "<leader>e", group = "Explorer" },
        })
    end,
}
