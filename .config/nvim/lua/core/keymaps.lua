local map = vim.keymap.set
local opts = { noremap = true, silent = true }

-- General
map("n", "<leader>qq", ":qa!<CR>", opts)
map("n", "<leader>w", ":w<CR>", opts)
map("n", "<leader>h", ":nohlsearch<CR>", opts)
map("i", "jk", "<Esc>", opts)
map("n", "<leader>d", function()
    require("snacks.dashboard").open()
end, opts)

-- Window nav
map("n", "<S-h>", "<C-w>h", opts)
map("n", "<S-j>", "<C-w>j", opts)
map("n", "<S-k>", "<C-w>k", opts)
map("n", "<S-l>", "<C-w>l", opts)

-- Buffers
map("n", "<leader>l", ":bnext<CR>", opts)
map("n", "<leader>h", ":bprevious<CR>", opts)
map("n", "<leader>bd", ":bdelete<CR>", opts)
map("n", "<leader>c", ":bp<bar>sp<bar>bn<bar>bd<CR>", opts)

-- Telescope (file finding)
map("n", "<leader>ff", "<cmd>Telescope find_files<CR>", opts)
map("n", "<leader>fg", "<cmd>Telescope live_grep<CR>", opts)
map("n", "<leader>fb", "<cmd>Telescope buffers<CR>", opts)
map("n", "<leader>fh", "<cmd>Telescope help_tags<CR>", opts)
map("n", "<leader>fr", "<cmd>Telescope oldfiles<CR>", opts)

-- Neo-tree file explorer
map("n", "<leader>e", "<cmd>Neotree toggle<CR>", opts)
map("n", "<leader>o", "<cmd>Neotree focus<CR>", opts)

-- ToggleTerm
map("n", "<leader>t", "<cmd>ToggleTerm<CR>", opts)
map("t", "<Esc>", [[<C-\><C-n>]], opts)

-- LSP (assigned once server attaches; see lsp.lua)
-- These are fallback in case which-key not loaded yet:
-- map("n", "gd", vim.lsp.buf.definition, opts)
-- map("n", "gr", vim.lsp.buf.references, opts)
-- map("n", "K", vim.lsp.buf.hover, opts)
-- map("n", "<leader>rn", vim.lsp.buf.rename, opts)
-- map("n", "<leader>ca", vim.lsp.buf.code_action, opts)
-- map("n", "<leader>f", function() vim.lsp.buf.format({ async = true }) end, opts)

-- Session Manager
map("n", "<leader>ss", ":AutoSession save<CR>", opts)
map("n", "<leader>sr", ":AutoSession restore<CR>", opts)
map("n", "<leader>sx", ":AutoSession delete<CR>", opts)
map("n", "<leader>se", ":AutoSession enable<CR>", opts)
map("n", "<leader>sd", ":AutoSession disable<CR>", opts)
map("n", "<leader>st", ":AutoSession toggle<CR>", opts)
map("n", "<leader>sp", ":AutoSession purgeOrphaned<CR>", opts)
map("n", "<leader>sl", ":AutoSession search<CR>", opts)
map("n", "<leader>sX", ":AutoSession deletePicker<CR>", opts)

map("n", "<leader>sh", ":split<CR>", opts)
map("n", "<leader>sv", ":vsplit<CR>", opts)
map("n", "<leader>sx", ":close<CR>", opts)
