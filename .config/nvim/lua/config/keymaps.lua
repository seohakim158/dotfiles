local map = vim.keymap.set

map("i", "jk", "<Esc>", { desc = "Leave insert mode" })
map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })
map("n", "<leader>w", "<cmd>write<CR>", { desc = "Save file" })
map("n", "<leader>q", "<cmd>quit<CR>", { desc = "Close window / quit" })
map("n", "<leader>Q", "<cmd>quitall<CR>", { desc = "Quit everything" })

map("n", "<C-h>", "<C-w>h", { desc = "Go to left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Go to lower window" })
map("n", "<C-k>", "<C-w>k", { desc = "Go to upper window" })
map("n", "<C-l>", "<C-w>l", { desc = "Go to right window" })

map("n", "<leader>sv", "<cmd>vsplit<CR>", { desc = "Split vertically" })
map("n", "<leader>sh", "<cmd>split<CR>", { desc = "Split horizontally" })
map("n", "<leader>sx", "<cmd>close<CR>", { desc = "Close this split" })

map("n", "<leader>bd", "<cmd>bdelete<CR>", { desc = "Close buffer" })

map("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })
map("v", "<", "<gv", { desc = "Indent left" })
map("v", ">", ">gv", { desc = "Indent right" })
map("n", "<C-d>", "<C-d>zz", { desc = "Half page down" })
map("n", "<C-u>", "<C-u>zz", { desc = "Half page up" })
map("n", "n", "nzzzv", { desc = "Next search result" })
map("n", "N", "Nzzzv", { desc = "Previous search result" })
map("x", "<leader>p", [["_dP]], { desc = "Paste without overwriting clipboard" })

map("n", "<leader>tt", function()
  -- Open the terminal in the directory of the current file, falling back
  -- to Neovim's current working directory for unnamed/special buffers.
  local dir = vim.fn.expand("%:p:h")
  if dir == "" or vim.fn.isdirectory(dir) == 0 then dir = vim.fn.getcwd() end
  vim.cmd("botright 12split")
  vim.cmd("enew!") -- fresh buffer: termopen() reuses the current buffer otherwise,
  -- which would hijack the file buffer (keeping its filetype/LSP clients)
  vim.fn.termopen(vim.o.shell, { cwd = dir })
  vim.cmd("startinsert")
end, { desc = "Open terminal in current directory" })
map("t", "<Esc><Esc>", [[<C-\><C-n>]], { desc = "Terminal: back to normal mode" })

map("n", "<leader>d", vim.diagnostic.open_float, { desc = "Show diagnostic" })

map("n", "<S-h>", "<cmd>bprevious<CR>", { desc = "Previous buffer" })
map("n", "<S-l>", "<cmd>bnext<CR>", { desc = "Next buffer" })
map("n", "[q", "<cmd>cprev<CR>", { desc = "Previous quickfix" })
map("n", "]q", "<cmd>cnext<CR>", { desc = "Next quickfix" })
map("n", "<A-j>", "<cmd>m .+1<CR>==", { desc = "Move line down" })
map("n", "<A-k>", "<cmd>m .-2<CR>==", { desc = "Move line up" })
map("n", "<leader>cd", vim.diagnostic.setloclist, { desc = "Diagnostics to location list" })
