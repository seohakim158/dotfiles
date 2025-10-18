local o = vim.opt

o.termguicolors = true
o.number = true
o.relativenumber = true
o.cursorline = true
o.signcolumn = "yes"
o.wrap = false
o.scrolloff = 6
o.sidescrolloff = 6
o.splitbelow = true
o.splitright = true
o.ignorecase = true
o.smartcase = true
o.updatetime = 200
o.timeoutlen = 400
o.completeopt = { "menu", "menuone", "noselect" }
o.clipboard = "unnamedplus"
o.undofile = true
o.swapfile = false
o.tabstop = 2
o.shiftwidth = 2
o.expandtab = true
o.termguicolors = true

-- Colorscheme default (applied after plugins load)
local schemes = { "tokyonight", "habamax", "catppuccin", "gruvbox" }
-- pick one at random
math.randomseed(os.time())
vim.g._preferred_colorscheme = schemes[math.random(#schemes)]
