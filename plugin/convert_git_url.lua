if vim.g.loaded_convert_git_url ~= nil then
	return
end
vim.g.loaded_convert_git_url = 1

local convert = require("convert-git-url").convert

--- Byte range [start, finish] (1-indexed, inclusive) of the WORD under the
--- cursor on the current line, or nil if the cursor is on whitespace.
local function cword_range(line, col)
	if line:sub(col, col):match("%s") or line == "" then
		return nil
	end
	local s, e = col, col
	while s > 1 and line:sub(s - 1, s - 1):match("%S") do
		s = s - 1
	end
	while e < #line and line:sub(e + 1, e + 1):match("%S") do
		e = e + 1
	end
	return s, e
end

vim.api.nvim_create_user_command("ConvertGitUrl", function()
	local line = vim.api.nvim_get_current_line()
	local col = vim.fn.col(".")
	local s, e = cword_range(line, col)
	if not s then
		vim.notify("ConvertGitUrl: no word under cursor", vim.log.levels.WARN)
		return
	end

	local word = line:sub(s, e)
	local converted = convert(word)
	if not converted then
		vim.notify("ConvertGitUrl: not a git URL: " .. word, vim.log.levels.WARN)
		return
	end

	local row = vim.fn.line(".") - 1
	vim.api.nvim_buf_set_text(0, row, s - 1, row, e, { converted })
end, { force = true })
