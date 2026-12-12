local function pick(source, opts)
	return function()
		Snacks.picker[source](opts)
	end
end

return {
	"folke/snacks.nvim",
	priority = 1000,
	lazy = false,
	config = require("custom.configs.snacks"),
	keys = {
		{ "<leader>lg", function() Snacks.lazygit() end, desc = "LazyGit" },

		-- pickers
		{ "<leader><space>", pick("buffers"), desc = "[ ] Find existing buffers" },
		{ "<leader>/", pick("lines"), desc = "[/] Fuzzily search in current buffer" },
		{ "<leader>gb", pick("git_branches"), desc = "Search [G]it [B]ranches" },
		{ "<leader>gd", pick("git_status"), desc = "Search [G]it [D]iff Files" },
		{ "<leader>ff", pick("files"), desc = "[F]ind [F]iles" },
		{ "<leader>sg", pick("grep"), desc = "[S]earch using live [G]rep" },
		{ "<leader>ss", pick("lsp_symbols"), desc = "[S]earch [S]ymbols" },
		{ "<leader>sw", pick("lsp_workspace_symbols"), desc = "[S]earch [W]orkspace" },
		{ "gr", pick("lsp_references"), nowait = true, desc = "[G]oto [R]eferences" },
		{ "<leader>st", function() require("custom.configs.picker").theme_picker() end, desc = "[S]earch [T]hemes" },
		{ "gw", function() require("custom.configs.picker").worktree_picker() end, desc = "[G]it [W]orktree" },
	},
}
