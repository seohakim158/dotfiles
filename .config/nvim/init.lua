if vim.fn.has("nvim-0.11") == 0 then
	vim.api.nvim_echo({ { "This config needs Neovim 0.11 or newer. Please update.", "ErrorMsg" } }, true, {})
	return
end

vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("config.options")
require("config.theme")
require("config.keymaps")
require("config.autocmds")
require("config.lazy")
