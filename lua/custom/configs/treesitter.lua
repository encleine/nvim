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
		-- noice cmdline highlighting
		"regex",
		"bash",
	})

	-- nvim-treesitter's indentexpr re-walks the tree on every new line: ~330ms per <CR>/o
	-- on a 54k-line file. Above this size keep the filetype's regular indent instead.
	local TS_INDENT_MAX_LINES = 5000

	-- Native treesitter: highlighting + indentation for any filetype with a parser
	vim.api.nvim_create_autocmd("FileType", {
		group = vim.api.nvim_create_augroup("treesitter-start", { clear = true }),
		callback = function(args)
			if
				pcall(vim.treesitter.start, args.buf)
				and vim.api.nvim_buf_line_count(args.buf) <= TS_INDENT_MAX_LINES
			then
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
