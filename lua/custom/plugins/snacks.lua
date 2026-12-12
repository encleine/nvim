return {
	"folke/snacks.nvim",
	priority = 1000,
	lazy = false,
	config = require("custom.configs.snacks"),
	keys = {
		{
			"<leader>lg",
			function()
				Snacks.lazygit()
			end,
			desc = "LazyGit",
		},
	},
}
