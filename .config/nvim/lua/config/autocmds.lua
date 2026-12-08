local augroup = vim.api.nvim_create_augroup("user_config", { clear = true })
local autocmd = vim.api.nvim_create_autocmd

autocmd("TextYankPost", {
  group = augroup,
  callback = function() (vim.hl or vim.highlight).on_yank() end,
})

autocmd("BufReadPost", {
  group = augroup,
  callback = function(args)
    local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
    local lines = vim.api.nvim_buf_line_count(args.buf)
    if mark[1] > 0 and mark[1] <= lines then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

autocmd("VimResized", { group = augroup, command = "tabdo wincmd =" })

autocmd("FileType", {
  group = augroup,
  pattern = { "help", "qf", "man", "checkhealth", "lspinfo" },
  callback = function(args)
    vim.keymap.set("n", "q", "<cmd>close<CR>", { buffer = args.buf, silent = true })
  end,
})

autocmd("TermOpen", {
  group = augroup,
  callback = function()
    vim.opt_local.number = false
    vim.opt_local.relativenumber = false
  end,
})

autocmd({ "FocusGained", "TermClose", "TermLeave" }, {
  group = augroup,
  callback = function()
    if vim.o.buftype ~= "nofile" then vim.cmd("checktime") end
  end,
})

autocmd("BufWritePre", {
  group = augroup,
  callback = function(args)
    if args.match:match("^%w%w+:[\\/][\\/]") then return end
    vim.fn.mkdir(vim.fn.fnamemodify(vim.uv.fs_realpath(args.match) or args.match, ":p:h"), "p")
  end,
})

autocmd("FileType", {
  group = augroup,
  pattern = { "markdown", "gitcommit", "text" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
    vim.opt_local.spell = true
  end,
})

autocmd("BufWritePre", {
  group = augroup,
  callback = function()
    if vim.bo.filetype == "markdown" or vim.bo.filetype == "diff" or not vim.bo.modifiable then return end
    local view = vim.fn.winsaveview()
    vim.cmd([[silent! keeppatterns %s/\s\+$//e]])
    vim.fn.winrestview(view)
  end,
})

local function toggle_statusline()
  vim.schedule(function()
    vim.o.laststatus = vim.bo.filetype == "snacks_dashboard" and 0 or 3
  end)
end
autocmd("BufEnter", { group = augroup, callback = toggle_statusline })
autocmd("User", { group = augroup, pattern = { "SnacksDashboardOpened", "VeryLazy" }, callback = toggle_statusline })
