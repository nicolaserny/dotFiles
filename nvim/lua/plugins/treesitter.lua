return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main",
	build = ":TSUpdate",
	lazy = false,
	dependencies = {
		"windwp/nvim-ts-autotag",
	},
	config = function()
		require("nvim-treesitter").install({
			"tsx",
			"typescript",
			"javascript",
			"toml",
			"json",
			"yaml",
			"html",
			"scss",
			"css",
			"lua",
			"vim",
			"dockerfile",
			"dot",
			"bash",
			"c_sharp",
			"vue",
			"hcl",
			"markdown",
			"markdown_inline",
			"java",
			"kotlin",
			"swift",
			"objc",
			"gitcommit",
			"git_rebase",
			"diff",
		})

		-- The main branch only installs parsers; highlighting must be started per buffer
		vim.api.nvim_create_autocmd("FileType", {
			group = vim.api.nvim_create_augroup("treesitter_start", { clear = true }),
			callback = function(args)
				pcall(vim.treesitter.start, args.buf)
			end,
		})
	end,
}
