return {
  { "neovim/nvim-lspconfig" },
  {
    "mason-org/mason.nvim",
    opts = {
      ui = { icons = { package_installed = "+", package_pending = "~", package_uninstalled = "-" } },
    },
  },
  {
    "mason-org/mason-lspconfig.nvim",
    dependencies = { "mason-org/mason.nvim", "neovim/nvim-lspconfig", "saghen/blink.cmp" },
    opts = {
      ensure_installed = {
        "lua_ls", "pyright", "ts_ls", "bashls", "jsonls", "yamlls",
        "html", "cssls", "marksman",
      },
      -- stylua is installed via Mason as a formatter for conform.nvim, not as
      -- an LSP server. Without this, mason-lspconfig auto-enables it (it has
      -- an lspconfig entry) and `stylua --lsp` fails on old Mason builds.
      automatic_enable = { exclude = { "stylua" } },
    },
    config = function(_, opts)
      local ok, blink = pcall(require, "blink.cmp")
      if ok then vim.lsp.config("*", { capabilities = blink.get_lsp_capabilities() }) end

      vim.lsp.config("lua_ls", {
        -- Pin this explicitly: lua_ls must never attach to non-Lua buffers
        -- (e.g. Python), where it would report bogus Lua syntax errors.
        filetypes = { "lua" },
        settings = {
          Lua = {
            runtime = { version = "LuaJIT" },
            diagnostics = { globals = { "vim" } },
            workspace = { checkThirdParty = false, library = { vim.env.VIMRUNTIME } },
            telemetry = { enable = false },
          },
        },
      })

      -- LTeX's bundled JDK 11 is x86_64-only and dies on Apple Silicon
      -- ("Bad CPU type in executable"). Its launcher uses the bundled JDK
      -- only when JAVA_HOME is unset, so point it at the system JDK (arm64).
      vim.lsp.config("ltex", {
        cmd_env = { JAVA_HOME = vim.fn.trim(vim.fn.system("/usr/libexec/java_home")) },
      })

      require("mason-lspconfig").setup(opts)

      vim.diagnostic.config({
        virtual_text = { prefix = "●" },
        severity_sort = true,
        float = { border = "rounded" },
      })

      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("user_lsp", { clear = true }),
        callback = function(args)
          local function map(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = args.buf, desc = desc })
          end
          map("n", "gd", vim.lsp.buf.definition, "Go to definition")
          map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
          map("n", "<leader>rn", vim.lsp.buf.rename, "Rename symbol")
          map("n", "<leader>ca", vim.lsp.buf.code_action, "Code action")
        end,
      })
    end,
  },
}
