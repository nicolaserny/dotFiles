return {
    'neovim/nvim-lspconfig',
    dependencies = {
        'stevearc/conform.nvim',

        -- LSP Support
        { 'mason-org/mason.nvim' },
        { 'mason-org/mason-lspconfig.nvim' },

        -- Completion (configured in completion.lua)
        'saghen/blink.cmp',

        'j-hui/fidget.nvim',
    },
    config = function()
        require("conform").setup({
            formatters_by_ft = {
                javascript      = { "prettier", lsp_format = "fallback" },
                javascriptreact = { "prettier", lsp_format = "fallback" },
                typescript      = { "prettier", lsp_format = "fallback" },
                typescriptreact = { "prettier", lsp_format = "fallback" },
                vue             = { "prettier", lsp_format = "fallback" },
                json            = { "prettier", lsp_format = "fallback" },
                css             = { "prettier", lsp_format = "fallback" },
                html            = { "prettier", lsp_format = "fallback" },
                markdown        = { "prettier", lsp_format = "fallback" },
                java            = { "google-java-format", lsp_format = "fallback" },
                kotlin          = { "ktlint", lsp_format = "fallback" },
                swift           = { "swift", lsp_format = "fallback" },
            },
            format_on_save = {
                lsp_format = "fallback",
            },
        })

        -- Advertise blink.cmp completion capabilities to every server
        vim.lsp.config('*', {
            capabilities = require('blink.cmp').get_lsp_capabilities(),
        })

        vim.api.nvim_create_autocmd('LspAttach', {
            desc = 'LSP actions',
            callback = function(event)
                local opts = { buffer = event.buf }

                vim.keymap.set("n", "gd", function() vim.lsp.buf.definition() end, opts)
                vim.keymap.set("n", "gh", function() vim.lsp.buf.hover() end, opts)
                vim.keymap.set("n", "<leader>vs", function() vim.lsp.buf.workspace_symbol() end, opts)
                vim.keymap.set("n", "<leader>vd", function() vim.diagnostic.open_float() end, opts)
                vim.keymap.set("n", "<leader>)", function() vim.diagnostic.jump({ count = 1, float = true }) end, opts)
                vim.keymap.set("n", "<leader>(", function() vim.diagnostic.jump({ count = -1, float = true }) end, opts)
                vim.keymap.set("n", "<leader>ca", function() vim.lsp.buf.code_action() end, opts)
                vim.keymap.set("n", "<leader>vr", function() vim.lsp.buf.references() end, opts)
                vim.keymap.set("n", "<leader>rn", function() vim.lsp.buf.rename() end, opts)
                vim.keymap.set("i", "<C-v>", function() vim.lsp.buf.signature_help() end, opts)
            end,
        })

        require("fidget").setup({})
        require('mason').setup({})
        require('mason-lspconfig').setup({
            ensure_installed = { "cssls", "dockerls", "eslint", "html", "tailwindcss",
                "terraformls", "ts_ls", "vimls", "lua_ls", "kotlin_language_server"
            },
            automatic_enable = true,
        })

        -- sourcekit-lsp is provided by Xcode / Command Line Tools, not Mason
        vim.lsp.enable("sourcekit")

        vim.diagnostic.config({
            virtual_text = true,
            signs = true,
            update_in_insert = false,
            underline = true,
            severity_sort = true,
            float = {
                focusable = false,
                style = 'minimal',
                border = 'rounded',
                source = true,
                header = '',
                prefix = '',
            },
        })
    end
}
