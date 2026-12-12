return function()
	local hooks = require("ibl.hooks")
	-- ibl re-runs this on every ColorScheme, so read the current palette each time
	hooks.register(hooks.type.HIGHLIGHT_SETUP, function()
		local palette = require("custom.setting.json").palette()
		vim.api.nvim_set_hl(0, "blankLine_scope_pink", { fg = palette.pink })
	end)

	vim.g.rainbow_delimiters = { highlight = "RainbowRed" }

	require("ibl").setup({
		indent = {
			char = "┇",
		},
		-- indent = { char = "" },
		whitespace = { remove_blankline_trail = true },
		scope = {
			highlight = "blankLine_scope_pink",
			char = "┃",
		},
	})

	hooks.register(hooks.type.SCOPE_HIGHLIGHT, hooks.builtin.scope_highlight_from_extmark)
end
