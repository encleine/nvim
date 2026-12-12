-- [[ SQL: comment string and tab width ]]
vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("sqlSettings", { clear = true }),
	pattern = "sql",
	callback = function()
		vim.bo.commentstring = "-- %s"
		vim.bo.tabstop = 4
	end,
})
