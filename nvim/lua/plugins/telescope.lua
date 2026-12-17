return {
    'nvim-telescope/telescope.nvim',
    version = '0.2.x',
    cmd = "Telescope",
    keys = {
        "<leader>ff", "<leader>fg", "<leader>fb", "<leader>fh",
        "<leader>fk", "<leader>fc", "<leader>fp", "<leader>fw",
        "<leader>fr", "<C-p>",
    },
    dependencies = { 'nvim-lua/plenary.nvim', { 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' }, "folke/trouble.nvim" },
    config = function()
        local actions = require "telescope.actions"
        local trouble = require("trouble.sources.telescope")
        local previewers = require('telescope.previewers')

        -- show images in the preview with snacks.nvim (Ghostty), text files as usual
        local function preview_maker(filepath, bufnr, opts)
            if Snacks.image.supports(filepath) then
                Snacks.image.buf.attach(bufnr, { src = filepath })
            else
                previewers.buffer_previewer_maker(filepath, bufnr, opts)
            end
        end

        require('telescope').setup {
            defaults = {
                buffer_previewer_maker = preview_maker,
                mappings = {
                    i = {
                        ["<C-s>"] = actions.send_selected_to_qflist + actions.open_qflist,
                        ["<c-t>"] = trouble.open,
                    },
                    n = {
                        ["<C-s>"] = actions.send_selected_to_qflist + actions.open_qflist,
                        ["<c-t>"] = trouble.open,
                    }
                },
                file_ignore_patterns = {
                    "node_modules",
                    ".work/.*",
                    ".cache/.*",
                    ".idea/.*",
                    "dist/.*",
                    ".git/.*"
                },
            },
            pickers = {
                live_grep = {
                    additional_args = function()
                        return { "--hidden" }
                    end
                },
                find_files = {
                    find_command = { "rg", "--hidden", "--files" },
                    prompt_prefix = "🔍 "
                },
            },
        }

        require('telescope').load_extension('fzf')

        local builtin = require('telescope.builtin')

        function GrepWithCurrentWord()
            builtin.grep_string { search = vim.fn.expand("<cword>") }
        end

        vim.api.nvim_set_keymap('n', '<leader>fw', '<Cmd>lua GrepWithCurrentWord()<CR>', { noremap = true })

        function CommandHistory()
            builtin.command_history({ sorter = require("telescope.sorters").get_substr_matcher() })
        end

        vim.api.nvim_set_keymap('n', '<leader>fr', '<Cmd>lua CommandHistory()<CR>', { noremap = true })

        vim.keymap.set('n', '<leader>ff', builtin.find_files, {})
        vim.keymap.set('n', '<leader>fg', builtin.live_grep, {})
        vim.keymap.set('n', '<leader>fb', builtin.buffers, {})
        vim.keymap.set('n', '<leader>fh', builtin.help_tags, {})
        vim.keymap.set('n', '<leader>fk', builtin.keymaps, {})
        vim.keymap.set('n', '<leader>fc', builtin.commands, {})
        vim.keymap.set('n', '<leader>fp', builtin.resume, {})
        vim.keymap.set('n', '<C-p>', builtin.git_files, {})
    end
}
