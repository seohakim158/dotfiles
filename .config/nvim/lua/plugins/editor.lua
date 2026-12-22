return {
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      preset = "classic",
      delay = 300,
      icons = {
        mappings = false,
        breadcrumb = ">", separator = "->", group = "+",
        keys = {
          Up = "Up ", Down = "Down ", Left = "Left ", Right = "Right ",
          C = "C-", M = "M-", D = "D-", S = "S-", CR = "Enter ", Esc = "Esc ",
          ScrollWheelDown = "ScrollDown ", ScrollWheelUp = "ScrollUp ", NL = "NL ",
          BS = "BS ", Space = "Space ", Tab = "Tab ",
          F1 = "F1", F2 = "F2", F3 = "F3", F4 = "F4", F5 = "F5", F6 = "F6",
          F7 = "F7", F8 = "F8", F9 = "F9", F10 = "F10", F11 = "F11", F12 = "F12",
        },
      },
      spec = {
        { "<leader>f", group = "find" },
        { "<leader>b", group = "buffer" },
        { "<leader>s", group = "split" },
        { "<leader>g", group = "git" },
        { "<leader>c", group = "code" },
        { "<leader>t", group = "terminal" },
        { "<leader>x", group = "diagnostics" },
        { "<leader>S", group = "session" },
        { "<leader>l", group = "latex" },
      },
    },
  },
  {
    "nvim-telescope/telescope.nvim",
    branch = "master",
    dependencies = { "nvim-lua/plenary.nvim" },
    cmd = "Telescope",
    keys = {
      { "<leader>ff", "<cmd>Telescope find_files<CR>", desc = "Find files" },
      { "<leader>fg", "<cmd>Telescope live_grep<CR>", desc = "Search text in project" },
      { "<leader>fb", "<cmd>Telescope buffers<CR>", desc = "Open buffers" },
      { "<leader>fr", "<cmd>Telescope oldfiles<CR>", desc = "Recent files" },
      { "<leader>fh", "<cmd>Telescope help_tags<CR>", desc = "Help" },
      { "<leader>fd", "<cmd>Telescope diagnostics<CR>", desc = "Diagnostics" },
      { "<leader>fk", "<cmd>Telescope keymaps<CR>", desc = "Keymaps" },
    },
    opts = function()
      local actions = require("telescope.actions")
      return {
        defaults = {
          preview = { treesitter = false },
          file_ignore_patterns = { "^%.git/", "node_modules/" },
          mappings = {
            i = {
              ["<C-j>"] = actions.move_selection_next,
              ["<C-k>"] = actions.move_selection_previous,
            },
          },
        },
        pickers = { find_files = { hidden = true } },
      }
    end,
  },
  {
    "nvim-tree/nvim-tree.lua",
    lazy = false,
    keys = {
      { "<leader>e", "<cmd>NvimTreeFindFileToggle<CR>", desc = "Toggle file explorer (reveal current file)" },
      { "<leader>E", "<cmd>NvimTreeFindFile<CR>", desc = "Reveal current file in explorer" },
    },
    init = function()
      vim.g.loaded_netrw = 1
      vim.g.loaded_netrwPlugin = 1
    end,
    opts = {
      view = { width = 32 },
      filters = { dotfiles = false },
      git = { enable = false },
      renderer = {
        icons = {
          show = { file = false, folder = false, folder_arrow = true, git = false },
          glyphs = { folder = { arrow_closed = ">", arrow_open = "v" } },
        },
      },
    },
  },
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      signs = {
        add = { text = "+" }, change = { text = "~" }, delete = { text = "_" },
        topdelete = { text = "‾" }, changedelete = { text = "~" }, untracked = { text = "┆" },
      },
      on_attach = function(bufnr)
        local gs = require("gitsigns")
        local function map(lhs, rhs, desc)
          vim.keymap.set("n", lhs, rhs, { buffer = bufnr, desc = desc })
        end
        map("]c", function()
          if vim.wo.diff then vim.cmd.normal({ "]c", bang = true }) else gs.nav_hunk("next") end
        end, "Next change")
        map("[c", function()
          if vim.wo.diff then vim.cmd.normal({ "[c", bang = true }) else gs.nav_hunk("prev") end
        end, "Previous change")
        map("<leader>gp", gs.preview_hunk, "Preview change")
        map("<leader>gs", gs.stage_hunk, "Stage change")
        map("<leader>gr", gs.reset_hunk, "Reset change")
        map("<leader>gb", function() gs.blame_line({ full = true }) end, "Blame line")
      end,
    },
  },
  { "windwp/nvim-autopairs", event = "InsertEnter", opts = {} },
}
