local M = {}

-- tpipeline's default fillchar "\x1f" is a control char (2 cells wide), which newer
-- nvim rejects in nvim_eval_statusline. Must be a single printable byte (tpipeline
-- uses it in Lua patterns and byte comparisons).
M.fillchar = "`"

function M.fix_fillchar()
	vim.g.tpipeline_fillchar = M.fillchar
end

--- tpipeline#state#reload() re-runs tpipeline#initialize(), which resets the
--- fillchar, so restore it and redraw afterwards.
function M.reload()
	vim.cmd("silent! call tpipeline#state#reload()")
	M.fix_fillchar()
	vim.cmd("silent! call tpipeline#update()")
end

return M
