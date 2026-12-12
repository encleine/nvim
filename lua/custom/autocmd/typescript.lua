-- [[ JS/TS: 2-space indent ]]
vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("tsTabs", { clear = true }),
	pattern = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
	callback = function()
		vim.bo.expandtab = true
		vim.bo.tabstop = 2
		vim.bo.shiftwidth = 2
		vim.bo.softtabstop = 2
	end,
})
