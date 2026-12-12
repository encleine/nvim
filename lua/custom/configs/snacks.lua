return function()
	local function header()
		local art = require("custom.theme.art")[3]

		return string.format(
			[[
		if ! command -v lolcat &> /dev/null
		then 
			echo "%s"
		else 
			echo "%s" | lolcat
		fi]],
			art,
			art
		)
	end

	---@param opts snacks.Config?
	require("snacks").setup({
		input = {
			enabled = true,
			win = {
				position = "float",
				relative = "cursor",
				row = 1,
				col = 0,
				width = 1,
				border = "shadow",
			},
		},
		picker = {
			ui_select = true,
			-- Same look as the old telescope setup:
			--   default: telescope's layout (results + prompt left, preview right)
			--   files / git_branches: telescope's dropdown without preview
			layout = { preset = "telescope" },
			sources = {
				files = { layout = { preset = "select" } },
				git_branches = { layout = { preset = "select" } },
				-- `lines` ships its own layout (ivy + preview in the main window)
				lines = { layout = { preset = "telescope", preview = true } },
			},
			win = {
				input = {
					keys = {
						-- close straight from insert mode (like the old telescope setup)
						["<Esc>"] = { "close", mode = { "n", "i" } },
					},
					wo = { winblend = 10 },
				},
				list = { wo = { winblend = 10 } },
				preview = { wo = { winblend = 10 } },
			},
		},

		notifier = { enabled = true },
		-- files > 1.5MB (or minified) get filetype "bigfile": no treesitter, LSP, lint, ...
		bigfile = { enabled = true },
		dashboard = {
			enabled = true,
			width = 85,
			formats = {
				key = function()
					return {}
				end,
			},
			sections = {
				{
					pane = 2,
					section = "terminal",
					cmd = header(),
					height = 9,
					padding = 1,
					align = "center",
				},

				{
					icon = " ",
					title = "Recent Files",
					section = "recent_files",
					indent = 2,
					padding = 1,
					cwd = true,
				},
				{
					icon = " ",
					title = "Git Status",
					section = "terminal",
					enabled = function()
						return Snacks.git.get_root() ~= nil
					end,
					cmd = [=[

					if [ "$(git rev-parse --is-bare-repository)" = "true" ]; then

						BARE_PATH=$(git worktree list | head -n 1 | awk '{print $1}')

						git worktree list | awk -v AWK_PREFIX="${BARE_PATH}/" '
						  !/\(bare\)/ {
							sub(AWK_PREFIX, "", $1);
							printf "󰊢  ./%s branch %s\n", $1, $3
						  }
						'

					else 
						git status --short --branch --renames
					fi]=],
					height = 5,
					padding = 1,
					ttl = 5 * 60,
					indent = 2,
				},
				{
					pane = 2,
					section = "startup",
				},
			},
		},
	})
end
