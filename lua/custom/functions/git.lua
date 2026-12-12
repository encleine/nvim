local M = {}

local function parse(output)
	local status = { added = 0, changed = 0, removed = 0, untracked = 0 }

	-- `git status --porcelain`: XY <path>; X = staged, Y = unstaged
	for line in output:gmatch("[^\r\n]+") do
		local x, y = line:sub(1, 1), line:sub(2, 2)

		if x == "?" then
			status.untracked = status.untracked + 1
		elseif x == "A" then
			status.added = status.added + 1
		elseif x == "D" or y == "D" then
			status.removed = status.removed + 1
		elseif x ~= " " or y ~= " " then
			status.changed = status.changed + 1
		end
	end

	return status
end

local cache = { status = nil, running = false, dirty = false }

local function refresh()
	if cache.running then
		cache.dirty = true -- something changed mid-run: run once more afterwards
		return
	end
	cache.running = true
	-- --no-optional-locks: never take index.lock, so this can't clash with lazygit/git
	vim.system({ "git", "--no-optional-locks", "status", "--porcelain" }, { text = true }, function(res)
		local status = res.code == 0 and parse(res.stdout) or nil
		vim.schedule(function()
			cache.status = status
			cache.running = false
			vim.cmd.redrawtabline()
			if cache.dirty then
				cache.dirty = false
				refresh()
			end
		end)
	end)
end

-- Refresh only when the repo can have changed, instead of polling on every redraw.
local timer = assert(vim.uv.new_timer())
local function refresh_soon()
	timer:start(300, 0, vim.schedule_wrap(refresh)) -- debounce bursts (e.g. :wa)
end

vim.api.nvim_create_autocmd({ "BufWritePost", "FocusGained", "DirChanged", "TermClose", "ShellCmdPost" }, {
	group = vim.api.nvim_create_augroup("custom-git-status", { clear = true }),
	callback = refresh_soon,
})

--- Last known repo status (nil outside a git repo). Never blocks.
function M.Get_git_repo_status()
	return cache.status
end

M.refresh = refresh_soon
refresh_soon() -- first fetch (module may load after VimEnter, e.g. from the dashboard)

return M
