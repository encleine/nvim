return function()
	require("nvim-treesitter").install({
		"go",
		"lua",
		"tsx",
		"typescript",
		"sql",
		"html",
		"css",
		"json",
		"svelte",
		"markdown",
		"dockerfile",
		"yaml",
	})

	-- Native treesitter: highlighting + indentation for any filetype with a parser
	vim.api.nvim_create_autocmd("FileType", {
		group = vim.api.nvim_create_augroup("treesitter-start", { clear = true }),
		callback = function(args)
			if pcall(vim.treesitter.start, args.buf) then
				vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
			end
		end,
	})

	-- Incremental selection: same keys as before, backed by built-in v_an / v_in
	vim.keymap.set("n", "<leader><CR>", "van", { remap = true, desc = "Start node selection" })
	vim.keymap.set("x", "<CR>", "an", { remap = true, desc = "Expand selection to parent node" })
	vim.keymap.set("x", "<leader><CR>", "in", { remap = true, desc = "Shrink selection to child node" })

	vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float, { desc = "Open floating diagnostic message" })

	vim.filetype.add({
		extension = {
			gotmpl = "gotmpl",
		},
		pattern = {
			[".*/templates/.*%.tpl"] = "gotmpl",
		},
	})
end
