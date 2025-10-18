local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
    vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "https://github.com/folke/lazy.nvim.git",
        "--branch=stable",
        lazypath,
    })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
    spec = {
        { import = "plugins.colorscheme" },
        { import = "plugins.icons" },
        { import = "plugins.which-key" },
        { import = "plugins.telescope" },
        { import = "plugins.treesitter" },
        { import = "plugins.cmp" },
        { import = "plugins.gitsigns" },
        { import = "plugins.lualine" },
        { import = "plugins.bufferline" },
        { import = "plugins.neo-tree" },
        { import = "plugins.toggleterm" },
        { import = "plugins.comment" },
        { import = "plugins.autopairs" },
        { import = "plugins.indent-blankline" },
        { import = "plugins.ascii" },
        { import = "plugins.inspire" },
        { import = "plugins.snacks" },
        { import = "plugins.sessions" },
    },
    defaults = { lazy = false, version = false },
    checker = { enabled = false },
    performance = { rtp = { disabled_plugins = { "gzip", "tarPlugin", "zipPlugin", "netrwPlugin" } } },
})

-- Apply colorscheme set in core/options.lua
vim.schedule(function()
    local ok, _ = pcall(vim.cmd.colorscheme, vim.g._preferred_colorscheme)
    if not ok then pcall(vim.cmd.colorscheme, "habamax") end
end)
