return {
    "neovim/nvim-lspconfig",
    dependencies = {
        "williamboman/mason.nvim",
        "williamboman/mason-lspconfig.nvim",
        "folke/neodev.nvim", -- Lua dev for Neovim
    },
    event = { "BufReadPre", "BufNewFile" },
    config = function()
        require("neodev").setup({})
        require("mason").setup({
            ui = { border = "rounded", icons = { package_installed = "●", package_pending = "○", package_uninstalled = "○" } },
        })
        require("mason-lspconfig").setup({
            ensure_installed = {
                "lua_ls", "ts_ls", "jsonls", "bashls", "pyright", "marksman", "yamlls",
            },
            automatic_installation = true,
        })

        local lspconfig = require("lspconfig")

        local on_attach = function(_, bufnr)
            local map = function(mode, lhs, rhs) vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, silent = true }) end
            map("n", "gd", vim.lsp.buf.definition)
            map("n", "gr", vim.lsp.buf.references)
            map("n", "gi", vim.lsp.buf.implementation)
            map("n", "K", vim.lsp.buf.hover)
            map("n", "<leader>rn", vim.lsp.buf.rename)
            map("n", "<leader>ca", vim.lsp.buf.code_action)
            map("n", "<leader>f", function() vim.lsp.buf.format({ async = true }) end)
            map("n", "gl", vim.diagnostic.open_float)
            map("n", "[d", vim.diagnostic.goto_prev)
            map("n", "]d", vim.diagnostic.goto_next)
        end

        local capabilities = vim.lsp.protocol.make_client_capabilities()
        local ok_cmp, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
        if ok_cmp then
            capabilities = cmp_nvim_lsp.default_capabilities(capabilities)
        end

        -- Servers
        lspconfig.lua_ls.setup({
            on_attach = on_attach,
            capabilities = capabilities,
            settings = {
                Lua = {
                    workspace = { checkThirdParty = false },
                    diagnostics = { globals = { "vim" } },
                },
            },
        })

        lspconfig.ts_ls.setup({ on_attach = on_attach, capabilities = capabilities })
        lspconfig.jsonls.setup({ on_attach = on_attach, capabilities = capabilities })
        lspconfig.bashls.setup({ on_attach = on_attach, capabilities = capabilities })
        lspconfig.pyright.setup({ on_attach = on_attach, capabilities = capabilities })
        lspconfig.marksman.setup({ on_attach = on_attach, capabilities = capabilities })
        lspconfig.yamlls.setup({ on_attach = on_attach, capabilities = capabilities })

        -- Diagnostics styling
        vim.diagnostic.config({
            virtual_text = { prefix = "●" },
            severity_sort = true,
            float = { border = "rounded" },
        })
    end,
}
