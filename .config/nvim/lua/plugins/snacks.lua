return {
  "folke/snacks.nvim",
  priority = 1000,
  lazy = false,
  keys = {
    { "<leader>h", function() Snacks.dashboard.open() end, desc = "Home screen" },
    { "<leader>gg", function() Snacks.lazygit() end, desc = "Lazygit (needs lazygit installed)" },
    { "]]", function() Snacks.words.jump(vim.v.count1) end, desc = "Next reference" },
    { "[[", function() Snacks.words.jump(-vim.v.count1) end, desc = "Previous reference" },
  },
  opts = {
    bigfile = { enabled = true },
    quickfile = { enabled = true },
    words = { enabled = true },
    lazygit = { enabled = true },
    notifier = {
      enabled = true,
      style = "compact",
      icons = { error = "E", warn = "W", info = "I", debug = "D", trace = "T" },
    },
    dashboard = {
      enabled = true,
      preset = {
        keys = {
          { key = "f", desc = "Find file", action = ":Telescope find_files" },
          { key = "g", desc = "Find text", action = ":Telescope live_grep" },
          { key = "r", desc = "Recent files", action = ":Telescope oldfiles" },
          { key = "n", desc = "New file", action = ":ene | startinsert" },
          { key = "c", desc = "Config", action = ":e $MYVIMRC" },
          { key = "l", desc = "Plugins", action = ":Lazy" },
          { key = "q", desc = "Quit", action = ":qa" },
        },
      },
      sections = {
        { section = "header" },
        { section = "keys", gap = 1, padding = 1 },
        { title = "Recent Files", section = "recent_files", indent = 2, padding = 1 },
        { title = "Projects", section = "projects", indent = 2, padding = 1 },
        { section = "startup" },
      },
    },
  },
}
