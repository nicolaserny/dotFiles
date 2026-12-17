-- Images in nvim through the kitty graphics protocol (Ghostty, also in tmux).
-- Only the image module is enabled. Check with :checkhealth snacks
return {
    'folke/snacks.nvim',
    priority = 1000,
    lazy = false,
    init = function()
        -- Inside tmux, snacks asks the terminal its name but tmux answers,
        -- so Ghostty is never detected. Ask tmux which terminal the client is.
        if vim.env.TMUX then
            local term = vim.fn.system({ 'tmux', 'display-message', '-p', '#{client_termname}' })
            if vim.v.shell_error == 0 and term:find('ghostty') then
                vim.env.SNACKS_GHOSTTY = 'true'
            end
        end
    end,
    ---@type snacks.Config
    opts = {
        image = { enabled = true },
    },
}
