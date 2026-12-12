-- [[ HTML: 4-space indent ]]
vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("htmlTabs", { clear = true }),
	pattern = "html",
	callback = function()
		vim.bo.expandtab = true
		vim.bo.tabstop = 4
		vim.bo.shiftwidth = 4
		vim.bo.softtabstop = 4
	end,
})
