-- Replaces obsidian.actions.move_note(), whose folder scan walks the whole vault
-- (.git, node_modules, ...) synchronously. The move steps mirror upstream's private move_note().
local M = {}

local function move(bufnr, directory, label)
	local log = require("obsidian.log")
	local src = vim.api.nvim_buf_get_name(bufnr)
	local dest = vim.fs.joinpath(directory, vim.fs.basename(src))
	if src == dest then
		return log.info("Note is already in that folder")
	end
	-- fs_rename silently replaces an existing file
	if vim.uv.fs_stat(dest) then
		return log.err("A note with that name already exists in '%s'", label)
	end
	local ok, err = vim.uv.fs_rename(src, dest)
	if not ok then
		return log.err("Failed to move note: " .. (err or "unknown error"))
	end
	require("obsidian.cache").notes.rename(src, dest)
	vim.api.nvim_buf_set_name(bufnr, dest)
	local write_ok, write_err = pcall(vim.api.nvim_buf_call, bufnr, function()
		vim.cmd("silent write!")
	end)
	if not write_ok then
		return log.err("Failed to save moved note: " .. tostring(write_err))
	end
	log.info("Moved note to '%s'", label)
end

function M.move_note()
	-- no fd, or not in a note: upstream handles both
	if vim.fn.executable("fd") == 0 or not vim.b.obsidian_buffer then
		return require("obsidian.actions").move_note()
	end

	local bufnr = vim.api.nvim_get_current_buf()
	local root = tostring(require("obsidian.api").resolve_workspace_dir())
	vim.system(
		{ "fd", "--type", "d", "--color", "never" },
		{ cwd = root, text = true },
		vim.schedule_wrap(function(res)
			if res.code ~= 0 then
				return require("obsidian.log").err("Failed to list folders: " .. (res.stderr or ""))
			end
			local dirs = vim.split(res.stdout, "\n", { trimempty = true })
			table.sort(dirs)
			local choices = { { filename = root, text = "/" } }
			for _, dir in ipairs(dirs) do
				dir = dir:gsub("/$", "")
				choices[#choices + 1] = { filename = vim.fs.joinpath(root, dir), text = dir .. "/" }
			end

			local picker = require("obsidian.picker")
			picker.select(choices, {
				format_item = function(item)
					return item.text
				end,
				preview_item = function(item)
					return picker.preview_path(item.filename)
				end,
			}, function(items)
				local item = items and items[1]
				if item then
					move(bufnr, item.filename, item.text)
				end
			end)
		end)
	)
end

return M
