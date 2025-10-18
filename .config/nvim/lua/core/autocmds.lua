local aug = vim.api.nvim_create_augroup
local au = vim.api.nvim_create_autocmd

-- Highlight on yank
au("TextYankPost", {
    group = aug("YankHighlight", {}),
    callback = function() vim.highlight.on_yank() end,
})

-- Resize splits evenly
au("VimResized", {
    group = aug("ResizeSplits", {}),
    command = "tabdo wincmd =",
})

-- Close some filetypes with q
au("FileType", {
    group = aug("CloseWithQ", {}),
    pattern = { "help", "qf", "lspinfo", "notify", "checkhealth", "neo-tree" },
    callback = function()
        vim.keymap.set("n", "q", "<cmd>close<CR>", { buffer = true, silent = true })
    end,
})
