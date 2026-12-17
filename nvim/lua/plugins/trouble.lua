return {
    "folke/trouble.nvim",
    cmd = "Trouble",
    keys = { "<leader>xq", "<leader>xd" },
    dependencies = "nvim-tree/nvim-web-devicons",
    config = function()
        require("trouble").setup {}
        vim.keymap.set("n", "<leader>xq", "<cmd>Trouble qflist toggle<cr>",
            { silent = true, noremap = true }
        )
        vim.keymap.set("n", "<leader>xd", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>",
            { silent = true, noremap = true }
        )
    end
}
