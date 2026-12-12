local function reload_ghostty(ordinal)
	local dir = vim.fs.normalize("~/.config/ghostty/themes/")
	local ok, err = vim.uv.fs_copyfile(dir .. "/" .. ordinal, dir .. "/current-theme.conf")
	if not ok then
		vim.notify("ghostty theme: " .. tostring(err), vim.log.levels.WARN)
		return
	end
	vim.system({ "pkill", "-SIGUSR2", "ghostty" })
end

return {
	theme_picker = function()
		-- ALL Telescope requires moved inside this function
		local pickers = require("telescope.pickers")
		local finders = require("telescope.finders")
		local conf = require("telescope.config").values
		local actions = require("telescope.actions")
		local action_state = require("telescope.actions.state")

		-- The other local requires can also be moved here
		local settings = require("custom.setting.json")
		local palettes = require("custom.theme.base").palettes
		local monokai = require("monokai")
		local catppuccin = require("catppuccin")

		local colors = function(opts)
			opts = opts or {}
			pickers
				.new(opts, {
					prompt_title = "themes",
					sorter = conf.generic_sorter(opts),
					attach_mappings = function(prompt_bufnr, _)
						actions.select_default:replace(function()
							actions.close(prompt_bufnr)

							local selection = action_state.get_selected_entry()
							if not selection then
								return
							end

							local saved_palette = settings.palette()
							if saved_palette and selection.display == saved_palette.name then
								return
							end

							local palette = palettes[selection.display]
							if not palette then
								vim.notify("Unknown theme: " .. selection.display, vim.log.levels.ERROR)
								return
							end

							-- save first: ColorScheme hooks (ibl, etc.) read the saved palette
							settings.save_palette(palette)
							monokai.setup({})
							catppuccin.setup({})

							reload_ghostty(selection.ordinal)

							if palette.theme == "monokai" then
								monokai.setup({ palette = palette, italics = false })
								vim.cmd.colorscheme(palette.name)
								vim.api.nvim_set_hl(0, "LspCodeLens", { fg = palette.green, italic = true })
							else
								catppuccin.setup({ flavour = selection.display })
								vim.cmd.colorscheme("catppuccin")
								vim.api.nvim_set_hl(0, "LspCodeLens", { fg = palette.teal, italic = true })
							end

							require("custom.functions.tpipeline").reload()
							require("custom.configs.lualine").setup(palette)
						end)
						return true
					end,

					finder = finders.new_table({
						results = settings.settings().palettes,
						entry_maker = function(entry)
							return {
								value = entry,
								display = entry[1],
								ordinal = entry[2],
								type = "theme",
							}
						end,
					}),
				})
				:find()
		end
		colors(require("telescope.themes").get_dropdown({}))
	end,
}
