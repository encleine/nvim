-- [[ Go: tabs shown 4 wide (ftplugin already sets noexpandtab, shiftwidth=0) ]]
vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("goTabs", { clear = true }),
	pattern = "go",
	callback = function()
		vim.bo.tabstop = 4
	end,
})
