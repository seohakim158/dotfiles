return {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
        signs = {
            add = { text = "▎" },
            change = { text = "▎" },
            delete = { text = "▁" },
            topdelete = { text = "▔" },
            changedelete = { text = "▎" },
            untracked = { text = "▎" },
        },
        on_attach = function(bufnr)
            local gs = package.loaded.gitsigns
            local map = function(mode, l, r) vim.keymap.set(mode, l, r, { buffer = bufnr, silent = true }) end
            map("n", "]h", gs.next_hunk)
            map("n", "[h", gs.prev_hunk)
            map("n", "<leader>hs", gs.stage_hunk)
            map("n", "<leader>hr", gs.reset_hunk)
            map("n", "<leader>hp", gs.preview_hunk)
            map("n", "<leader>hb", function() gs.blame_line({ full = true }) end)
        end,
    },
}
