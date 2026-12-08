local o = vim.opt

o.number = true
o.relativenumber = true
o.cursorline = true
o.signcolumn = "yes"

o.mouse = "a"
o.clipboard = "unnamedplus"
o.confirm = true
o.undofile = true
o.swapfile = false
o.updatetime = 250
o.timeoutlen = 400

o.ignorecase = true
o.smartcase = true
o.inccommand = "split"

o.splitright = true
o.splitbelow = true
o.scrolloff = 8
o.sidescrolloff = 8
o.wrap = false

o.tabstop = 2
o.shiftwidth = 2
o.expandtab = true
o.smartindent = true

o.completeopt = { "menu", "menuone", "noselect", "popup" }

o.termguicolors = true
o.winborder = "rounded"

o.guicursor = table.concat({
	"n-v-c-sm:block-Cursor/lCursor-blinkwait400-blinkoff300-blinkon500",
	"i-ci-ve:ver30-Cursor/lCursor-blinkwait400-blinkoff300-blinkon500",
	"r-cr-o:hor25-Cursor/lCursor-blinkwait400-blinkoff300-blinkon500",
}, ",")

o.breakindent = true
o.list = true
o.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
o.pumheight = 12
o.showmode = false
o.showtabline = 2 -- always show the tab bar, even with a single tab
o.foldmethod = "expr"
o.foldexpr = "v:lua.vim.treesitter.foldexpr()"
o.foldlevelstart = 99
o.autowrite = true
o.virtualedit = "block"
o.spelllang = "en"
o.ruler = false
