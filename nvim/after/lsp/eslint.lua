local flat_config_files = {
    'eslint.config.js',
    'eslint.config.mjs',
    'eslint.config.cjs',
    'eslint.config.ts',
    'eslint.config.mts',
    'eslint.config.cts',
}

return {
    -- Pick flat config or eslintrc per project, based on which config file exists.
    -- Runs before any document is sent, so the server reads the updated settings.
    -- on_init is used instead of before_init so lspconfig's before_init is kept.
    on_init = function(client)
        if not client.root_dir then
            return
        end
        local flat_config = vim.fs.find(flat_config_files, {
            path = client.root_dir,
            upward = true,
            type = 'file',
            limit = 1,
        })[1]
        client.settings.useFlatConfig = flat_config ~= nil
    end,
}
