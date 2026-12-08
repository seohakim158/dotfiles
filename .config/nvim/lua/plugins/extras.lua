return {
  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    opts = function()
      local w, g = "#ffffff", "#c8c8c8"
      local function section(fg, bold)
        return { fg = fg, bg = "NONE", gui = bold and "bold" or "NONE" }
      end
      local active = { a = section(w, true), b = section(w), c = section(g) }
      local theme = {
        normal = active,
        insert = active,
        visual = active,
        replace = active,
        command = active,
        terminal = active,
        inactive = { a = section(g), b = section(g), c = section(g) },
      }
      return {
        options = {
          theme = theme,
          icons_enabled = false,
          globalstatus = true,
          section_separators = "",
          component_separators = "|",
        },
        sections = {
          lualine_a = { "mode", { "filename", path = 1 } },
          lualine_b = {
            "branch",
            { "diff", colored = false, symbols = { added = "+", modified = "~", removed = "-" } },
            {
              "diagnostics",
              colored = false,
              symbols = { error = "E:", warn = "W:", info = "I:", hint = "H:" },
            },
          },
          lualine_c = {},
          lualine_x = { "filetype" },
          lualine_y = { "progress" },
          lualine_z = { "location" },
        },
      }
    end,
  },
  { "kylechui/nvim-surround", version = "*", event = "VeryLazy", opts = {} },
  {
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      indent = { char = "│", highlight = "IblIndent" },
      scope = { enabled = false },
    },
  },
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    keys = {
      {
        "<leader>cf",
        function()
          require("conform").format({ async = true, lsp_format = "fallback" })
        end,
        desc = "Format file",
      },
    },
    opts = {
      formatters_by_ft = {
        lua = { "stylua" },
        python = { "black" },
        sh = { "shfmt" },
        bash = { "shfmt" },
        javascript = { "prettier" },
        typescript = { "prettier" },
        javascriptreact = { "prettier" },
        typescriptreact = { "prettier" },
        json = { "prettier" },
        yaml = { "prettier" },
        html = { "prettier" },
        css = { "prettier" },
        markdown = { "prettier" },
      },
      format_on_save = { timeout_ms = 1000, lsp_format = "fallback" },
    },
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = { "mason-org/mason.nvim" },
    opts = {
      ensure_installed = { "stylua", "black", "shfmt", "prettier", "ruff", "shellcheck" },
      run_on_start = true,
    },
  },
}
