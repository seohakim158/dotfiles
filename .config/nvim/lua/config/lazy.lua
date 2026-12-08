local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local out = vim.fn.system({
    "git", "clone", "--filter=blob:none", "--branch=stable",
    "https://github.com/folke/lazy.nvim.git", lazypath,
  })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({ { "Failed to clone lazy.nvim (is git installed?):\n", "ErrorMsg" }, { out } }, true, {})
    return
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  spec = { { import = "plugins" } },
  checker = { enabled = false },
  change_detection = { notify = false },
  ui = {
    icons = {
      cmd = "[cmd] ", config = "[cfg] ", event = "[evt] ", ft = "[ft] ", init = "[init] ",
      import = "[imp] ", keys = "[key] ", lazy = "", loaded = "*", not_loaded = "o",
      plugin = "[plug] ", runtime = "[rt] ", require = "[req] ", source = "[src] ",
      start = "[start] ", task = "[task] ", list = { "*", "-", "+", "." },
    },
  },
})
