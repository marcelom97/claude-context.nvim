local M = {}

function M.get_relative_path(filepath)
	local cwd = vim.fn.getcwd()

	-- Get relative path from cwd
	if filepath:find(cwd, 1, true) == 1 then
		return filepath:sub(#cwd + 2)
	end

	return filepath
end

function M.get_filetype_language(filetype)
	local lang_map = {
		javascript = "javascript",
		typescript = "typescript",
		typescriptreact = "tsx",
		javascriptreact = "jsx",
		python = "python",
		lua = "lua",
		rust = "rust",
		go = "go",
		cpp = "cpp",
		c = "c",
		java = "java",
		ruby = "ruby",
		php = "php",
		html = "html",
		css = "css",
		scss = "scss",
		json = "json",
		yaml = "yaml",
		toml = "toml",
		markdown = "markdown",
		sh = "bash",
		zsh = "zsh",
		vim = "vim",
	}
	return lang_map[filetype] or filetype
end

function M.format_buffer(bufnr, range, opts)
	opts = opts or {}
	local format = opts.format or "markdown"
	local include_line_numbers = opts.include_line_numbers ~= false
	local max_lines = opts.max_buffer_lines or 1000

	bufnr = bufnr or vim.api.nvim_get_current_buf()
	local filepath = vim.api.nvim_buf_get_name(bufnr)
	local filetype = vim.bo[bufnr].filetype
	local language = M.get_filetype_language(filetype)

	local start_line, end_line
	if range then
		start_line = range.start_line
		end_line = range.end_line
	else
		start_line = 1
		end_line = vim.api.nvim_buf_line_count(bufnr)
	end

	if end_line - start_line + 1 > max_lines then
		return nil, string.format("Buffer too large (%d lines, max %d)", end_line - start_line + 1, max_lines)
	end

	if format == "mention" then
		local relative_path = M.get_relative_path(filepath)
		if range then
			return string.format("@%s:%d-%d", relative_path, start_line, end_line)
		else
			return string.format("@%s", relative_path)
		end
	end

	local lines = vim.api.nvim_buf_get_lines(bufnr, start_line - 1, end_line, false)

	local header
	if range then
		header = string.format("[Buffer: %s:%d-%d]", filepath, start_line, end_line)
	else
		header = string.format("[Buffer: %s]", filepath)
	end

	local content_lines = {}
	for i, line in ipairs(lines) do
		if include_line_numbers then
			table.insert(content_lines, string.format("%4d | %s", start_line + i - 1, line))
		else
			table.insert(content_lines, line)
		end
	end

	local formatted = string.format("%s\n```%s\n%s\n```", header, language, table.concat(content_lines, "\n"))

	return formatted
end

function M.format_selection(opts)
	opts = opts or {}
	local bufnr = vim.api.nvim_get_current_buf()

	local start_pos = vim.fn.getpos("'<")
	local end_pos = vim.fn.getpos("'>")

	local start_line = start_pos[2]
	local end_line = end_pos[2]

	-- If marks are not set (returns 0), fall back to current line
	if start_line == 0 or end_line == 0 then
		local cursor = vim.api.nvim_win_get_cursor(0)
		start_line = cursor[1]
		end_line = cursor[1]
		vim.notify("Visual selection marks not found, using current line", vim.log.levels.WARN)
	end

	return M.format_buffer(bufnr, {
		start_line = start_line,
		end_line = end_line,
	}, opts)
end

function M.format_diagnostics(bufnr, opts)
	opts = opts or {}
	bufnr = bufnr or vim.api.nvim_get_current_buf()

	local diagnostics = vim.diagnostic.get(bufnr)
	if #diagnostics == 0 then
		return nil
	end

	local filepath = vim.api.nvim_buf_get_name(bufnr)

	local severity_map = {
		[vim.diagnostic.severity.ERROR] = "ERROR",
		[vim.diagnostic.severity.WARN] = "WARN",
		[vim.diagnostic.severity.INFO] = "INFO",
		[vim.diagnostic.severity.HINT] = "HINT",
	}

	local error_count = 0
	local warn_count = 0
	for _, d in ipairs(diagnostics) do
		if d.severity == vim.diagnostic.severity.ERROR then
			error_count = error_count + 1
		elseif d.severity == vim.diagnostic.severity.WARN then
			warn_count = warn_count + 1
		end
	end

	local header_parts = {}
	if error_count > 0 then
		table.insert(header_parts, string.format("%d error%s", error_count, error_count > 1 and "s" or ""))
	end
	if warn_count > 0 then
		table.insert(header_parts, string.format("%d warning%s", warn_count, warn_count > 1 and "s" or ""))
	end

	local header = string.format("[Diagnostics: %s in %s]", table.concat(header_parts, ", "), filepath)

	local lines = {}
	for _, d in ipairs(diagnostics) do
		local severity = severity_map[d.severity] or "UNKNOWN"
		local msg = string.format("- Line %d [%s]: %s", d.lnum + 1, severity, d.message)
		if d.source then
			msg = msg .. string.format(" (source: %s)", d.source)
		end
		table.insert(lines, msg)
	end

	return string.format("%s\n%s", header, table.concat(lines, "\n"))
end

function M.format_position(opts)
	opts = opts or {}
	local format = opts.format or "markdown"
	local bufnr = vim.api.nvim_get_current_buf()
	local filepath = vim.api.nvim_buf_get_name(bufnr)
	local cursor = vim.api.nvim_win_get_cursor(0)
	local line = cursor[1]
	local col = cursor[2] + 1

	if format == "mention" then
		local relative_path = M.get_relative_path(filepath)
		return string.format("@%s:%d", relative_path, line)
	end

	return string.format("[Cursor: %s:%d:%d]", filepath, line, col)
end

return M
