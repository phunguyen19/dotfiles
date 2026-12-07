-- Convert visual selection to dash-case (kebab-case).
-- e.g. "myVariable_Name Here" -> "my-variable-name-here"
local M = {}

---@param s string
---@return string
function M.to_dash(s)
	local lead, body, trail = s:match("^(%s*)(.-)(%s*)$")
	body = body
		:gsub("(%l)(%u)", "%1-%2") -- myVar -> my-Var
		:gsub("(%d)(%u)", "%1-%2") -- v2Name -> v2-Name
		:gsub("(%u)(%u%l)", "%1-%2") -- HTTPServer -> HTTP-Server
		:gsub("[^%w]+", "-") -- spaces, _, ., etc. -> -
		:gsub("^-+", "")
		:gsub("-+$", "")
		:lower()
	return lead .. body .. trail
end

function M.dash_selection()
	local mode = vim.fn.mode()
	local regions = vim.fn.getregionpos(vim.fn.getpos("v"), vim.fn.getpos("."), { type = mode, eol = true })
	-- Apply bottom-up so earlier positions stay valid.
	for i = #regions, 1, -1 do
		local s, e = regions[i][1], regions[i][2]
		local row = s[2] - 1
		local line = vim.api.nvim_buf_get_lines(0, row, row + 1, true)[1]
		local scol = s[3] - 1
		local ecol = math.min(e[3], #line)
		if ecol > scol then
			local text = line:sub(scol + 1, ecol)
			vim.api.nvim_buf_set_text(0, row, scol, row, ecol, { M.to_dash(text) })
		end
	end
	vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "nx", false)
end

vim.keymap.set("x", "<leader>kd", M.dash_selection, { desc = "Convert selection to dash-case" })

return M
