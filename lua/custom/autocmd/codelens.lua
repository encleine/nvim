-- Since nvim 0.13 codelens auto-refreshes once enabled for a buffer.
vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("codelenses", { clear = true }),
	callback = function(args)
		local ft = vim.bo[args.buf].filetype
		if ft == "go" or ft == "gomod" then
			vim.lsp.codelens.enable(true, { bufnr = args.buf })
		end
	end,
})
