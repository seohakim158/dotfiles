return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    cond = function()
      return vim.fn.has("nvim-0.12") == 1 and vim.fn.executable("tree-sitter") == 1
    end,
    config = function()
      require("nvim-treesitter").install({
        "lua", "vim", "vimdoc", "bash", "json", "yaml", "toml", "markdown",
        "markdown_inline", "python", "javascript", "typescript", "html", "css",
        "latex", "bibtex",
      })
      vim.api.nvim_create_autocmd("FileType", {
        callback = function(args)
          -- Resolve the language from the filetype that fired this event
          -- (args.match), not from ambient buffer state, so a Python buffer
          -- can never be parsed with e.g. the Lua parser.
          local lang = vim.treesitter.language.get_lang(args.match)
          if lang then pcall(vim.treesitter.start, args.buf, lang) end
        end,
      })
    end,
  },
}
