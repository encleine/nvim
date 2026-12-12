return {
	-- Only provides default server configs (lsp/*.lua); setup uses native vim.lsp.config/enable.
	"neovim/nvim-lspconfig",
	dependencies = {
		{ "mason-org/mason.nvim", opts = {} }, -- installs binaries and adds them to PATH
		"WhoIsSethDaniel/mason-tool-installer.nvim",
		"saghen/blink.cmp", -- registers completion capabilities via vim.lsp.config("*")
		"b0o/schemastore.nvim",
	},

	config = require("custom.configs.lsp"),
}
