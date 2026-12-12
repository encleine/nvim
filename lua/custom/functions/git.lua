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

local cache = { status = nil, time = 0, running = false }
local TTL_MS = 2000

--- Returns the last known repo status (nil outside a git repo) and refreshes it
--- in the background, so callers like the tabline never block on git.
function M.Get_git_repo_status()
	if not cache.running and vim.uv.now() - cache.time > TTL_MS then
		cache.running = true
		vim.system({ "git", "status", "--porcelain" }, { text = true }, function(res)
			cache.status = res.code == 0 and parse(res.stdout) or nil
			cache.time = vim.uv.now()
			cache.running = false
			vim.schedule(function()
				vim.cmd.redrawtabline()
			end)
		end)
	end

	return cache.status
end

return M
