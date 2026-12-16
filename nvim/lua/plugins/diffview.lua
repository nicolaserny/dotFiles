local function default_branch()
    local ref = vim.fn.systemlist('git symbolic-ref --quiet --short refs/remotes/origin/HEAD')[1]
    if vim.v.shell_error == 0 and ref and ref ~= '' then
        return ref
    end
    for _, branch in ipairs({ 'main', 'master' }) do
        vim.fn.system('git rev-parse --verify --quiet ' .. branch)
        if vim.v.shell_error == 0 then
            return branch
        end
    end
    return 'main'
end

local function review_branch()
    vim.cmd('DiffviewOpen ' .. default_branch() .. '...HEAD')
end

return {
    'sindrets/diffview.nvim',
    cmd = { 'DiffviewOpen', 'DiffviewClose', 'DiffviewFileHistory' },
    keys = {
        { '<leader>gd', '<cmd>DiffviewOpen<cr>', desc = 'Review changes' },
        { '<leader>gD', review_branch, desc = 'Review branch' },
        { '<leader>gq', '<cmd>DiffviewClose<cr>', desc = 'Close review' },
    },
    config = function()
        local actions = require('diffview.actions')

        -- Default diffview maps that clash with global ones:
        -- <leader>e (<leader>es), <leader>b (<leader>bn/bp/bd), <leader>ca (LSP code action)
        local panel_keys = {
            { 'n', '<leader>e', false },
            { 'n', '<leader>b', false },
            { 'n', '<leader>ge', actions.focus_files, { desc = 'Focus file panel' } },
            { 'n', '<leader>gb', actions.toggle_files, { desc = 'Toggle file panel' } },
        }

        -- [x / ]x are awkward on a French keyboard
        local conflict_keys = {
            { 'n', '<leader>gx', actions.next_conflict, { desc = 'Next conflict' } },
            { 'n', '<leader>gX', actions.prev_conflict, { desc = 'Previous conflict' } },
        }

        require('diffview').setup({
            keymaps = {
                view = vim.list_extend(vim.list_extend({
                    { 'n', '<leader>ca', false },
                }, panel_keys), conflict_keys),
                file_panel = vim.list_extend(vim.list_extend({}, panel_keys), conflict_keys),
                file_history_panel = panel_keys,
            },
        })
    end,
}
