return {
  {
    -- Live LaTeX editing: latexmk compiles continuously; the PDF is
    -- viewed in a terminal pdfview pane (live-reloads on change and
    -- follows the cursor's page via the .page sidecar written below).
    -- Keys in .tex buffers (localleader = <Space>):
    --   <leader>ll  compile (press again via the same toggle to stop/cont.)
    --   <leader>lk  stop compilation   <leader>lc  clean aux files
    --   <leader>lt  table of contents  <leader>le  show errors (quickfix)
    "lervag/vimtex",
    lazy = false, -- VimTeX must not be lazy-loaded on filetype
    init = function()
      vim.g.tex_flavor = "latex"
      vim.g.vimtex_compiler_method = "latexmk"
      vim.g.vimtex_view_enabled = 0 -- no external viewer; terminal pdfview pane is used

      -- Terminal preview sync: pdfview (tmux pane) follows the
      -- cursor's page via a "<pdf>.page" sidecar written on save.
      vim.api.nvim_create_autocmd("BufWritePost", {
        group = vim.api.nvim_create_augroup("user_pdfwatch", { clear = true }),
        pattern = { "*.tex" },
        callback = function(args)
          local file = vim.fn.expand("%:p")
          local dir = vim.fn.fnamemodify(file, ":h")
          local pdfs = vim.fn.glob(dir .. "/*.pdf", false, true)
          if #pdfs == 0 then return end
          local pdf = pdfs[1]
          local cursor = vim.api.nvim_win_get_cursor(0)
          local input = ("%d:%d:%s"):format(cursor[1], cursor[2] + 1, file)
          for _, line in ipairs(vim.fn.systemlist({ "synctex", "view", "-i", input, "-o", pdf })) do
            local page = line:match("^Page:(%d+)")
            if page then vim.fn.writefile({ page }, pdf .. ".page") end
          end
        end,
      })
    end,
  },
}
