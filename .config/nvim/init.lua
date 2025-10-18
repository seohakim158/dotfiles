-- Set <leader> before anything else
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Core modules
require("core")

-- Plugin manager (lazy.nvim) bootstrap + plugins
require("plugins")

-- Optional: first-run helpers
-- :Lazy, :Mason
