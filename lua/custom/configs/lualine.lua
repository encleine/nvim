return {
	setup = function(opts)
		-- fix for lualine being bad: route the statusline to tpipeline.
		-- Patched once; setup() runs again on every theme switch.
		local lualine_nvim_opts = require("lualine.utils.nvim_opts")
		if not lualine_nvim_opts._tpipeline_patched then
			lualine_nvim_opts._tpipeline_patched = true
			local base_set = lualine_nvim_opts.set

			lualine_nvim_opts.set = function(name, val, scope)
				if vim.env.TMUX ~= nil and name == "statusline" then
					if scope and scope.window == vim.api.nvim_get_current_win() then
						vim.g.tpipeline_statusline = val
						vim.g.tpipeline_autoembed = 0
						vim.cmd("silent! call tpipeline#update()")
					end
					return
				end
				return base_set(name, val, scope)
			end
		end

		require("lualine").setup({

			sections = {
				lualine_b = { "branch", "location" },
				lualine_c = { "selectioncount" },
				lualine_x = {
					{
						require("noice").api.status.command.get,
						cond = require("noice").api.status.command.has,
					},
				},
				lualine_y = { "" },
				lualine_z = { "" },
			},

			extensions = {
				"oil",
				"mason",
				"lazy",
				"trouble",
			},

			options = require("custom.theme.lualine").options(opts),
		})
	end,
}
