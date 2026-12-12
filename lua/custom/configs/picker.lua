local function reload_ghostty(ordinal)
	local dir = vim.fs.normalize("~/.config/ghostty/themes/")
	local ok, err = vim.uv.fs_copyfile(dir .. "/" .. ordinal, dir .. "/current-theme.conf")
	if not ok then
		vim.notify("ghostty theme: " .. tostring(err), vim.log.levels.WARN)
		return
	end
	vim.system({ "pkill", "-SIGUSR2", "ghostty" })
end

--- Apply a theme entry from settings.json: { name, ghostty_theme_file }
local function apply_theme(name, ghostty_file)
	local settings = require("custom.setting.json")
	local palettes = require("custom.theme.base").palettes
	local monokai = require("monokai")
	local catppuccin = require("catppuccin")

	local saved_palette = settings.palette()
	if saved_palette and name == saved_palette.name then
		return
	end

	local palette = palettes[name]
	if not palette then
		vim.notify("Unknown theme: " .. name, vim.log.levels.ERROR)
		return
	end

	-- save first: ColorScheme hooks (ibl, etc.) read the saved palette
	settings.save_palette(palette)
	monokai.setup({})
	catppuccin.setup({})

	reload_ghostty(ghostty_file)

	if palette.theme == "monokai" then
		monokai.setup({ palette = palette, italics = false })
		vim.cmd.colorscheme(palette.name)
		vim.api.nvim_set_hl(0, "LspCodeLens", { fg = palette.green, italic = true })
	else
		catppuccin.setup({ flavour = name })
		vim.cmd.colorscheme("catppuccin")
		vim.api.nvim_set_hl(0, "LspCodeLens", { fg = palette.teal, italic = true })
	end

	require("custom.functions.tpipeline").reload()
	require("custom.configs.lualine").setup(palette)
end

--- `git worktree list --porcelain` -> { path, branch }[] (bare repo entry skipped)
local function list_worktrees()
	local res = vim.system({ "git", "worktree", "list", "--porcelain" }, { text = true }):wait()
	if res.code ~= 0 then
		return nil
	end

	local items, cur = {}, nil
	for line in (res.stdout .. "\n"):gmatch("(.-)\n") do
		if line:match("^worktree ") then
			cur = { path = line:sub(10) }
		elseif cur and line:match("^branch ") then
			cur.branch = line:sub(8):gsub("^refs/heads/", "")
		elseif cur and line == "detached" then
			cur.branch = "(detached)"
		elseif cur and line == "bare" then
			cur.bare = true
		elseif line == "" and cur then
			if not cur.bare then
				cur.text = (cur.branch or "") .. " " .. cur.path
				table.insert(items, cur)
			end
			cur = nil
		end
	end
	return items
end

return {
	theme_picker = function()
		local items = {}
		for _, entry in ipairs(require("custom.setting.json").settings().palettes or {}) do
			table.insert(items, { text = entry[1], name = entry[1], ghostty = entry[2] })
		end

		Snacks.picker({
			title = "Themes",
			items = items,
			format = "text",
			layout = { preset = "select" },
			confirm = function(picker, item)
				picker:close()
				if item then
					apply_theme(item.name, item.ghostty)
				end
			end,
		})
	end,

	-- Replaces the git-worktree telescope extension:
	--   <CR> switch, <M-c> create (branch = typed text or selection), <M-d> delete
	worktree_picker = function()
		local worktree = require("git-worktree")
		local items = list_worktrees()
		if not items then
			vim.notify("Not a git repository", vim.log.levels.WARN)
			return
		end

		Snacks.picker({
			title = "Git Worktrees",
			items = items,
			layout = { preset = "select" },
			format = function(item)
				return {
					{ item.branch or "", "SnacksPickerGitBranch" },
					{ "  " },
					{ vim.fn.fnamemodify(item.path, ":~"), "SnacksPickerComment" },
				}
			end,
			confirm = function(picker, item)
				picker:close()
				if item then
					worktree.switch_worktree(item.path)
				end
			end,
			actions = {
				worktree_delete = function(picker, item)
					if not item then
						return
					end
					picker:close()
					if vim.fn.confirm("Delete worktree " .. item.path .. "?", "&Yes\n&No", 2) ~= 1 then
						return
					end
					worktree.delete_worktree(item.path, false, {
						on_failure = vim.schedule_wrap(function()
							local msg = "Deletion failed (uncommitted changes?). Force delete?"
							if vim.fn.confirm(msg, "&Yes\n&No", 2) == 1 then
								worktree.delete_worktree(item.path, true)
							end
						end),
					})
				end,
				worktree_create = function(picker, item)
					local typed = picker.input:get()
					local branch = typed ~= "" and typed or (item and item.branch) or ""
					picker:close()
					vim.ui.input({ prompt = "Branch: ", default = branch }, function(b)
						if not b or b == "" then
							return
						end
						vim.ui.input({ prompt = "Path: ", default = b }, function(path)
							if path and path ~= "" then
								worktree.create_worktree(path, b)
							end
						end)
					end)
				end,
			},
			win = {
				input = {
					keys = {
						["<M-d>"] = { "worktree_delete", mode = { "n", "i" } },
						["<M-c>"] = { "worktree_create", mode = { "n", "i" } },
					},
				},
			},
		})
	end,
}
