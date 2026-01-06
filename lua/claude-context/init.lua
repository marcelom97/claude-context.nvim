local M = {}

local inject = require("claude-context.inject")
local formatter = require("claude-context.formatter")
local commands = require("claude-context.commands")

local config = {
	format = "mention",
	include_line_numbers = true,
	max_buffer_lines = 1000,
}

function M.setup(opts)
	config = vim.tbl_extend("force", config, opts or {})
	commands.setup(M)
end

local function send_context(text)
	if not text then
		vim.notify("No content to send", vim.log.levels.WARN)
		return
	end

	inject.inject_to_terminal(text)
end

function M.send_buffer()
	local opts = {
		format = config.format,
		include_line_numbers = config.include_line_numbers,
		max_buffer_lines = config.max_buffer_lines,
	}

	local formatted, err = formatter.format_buffer(nil, nil, opts)
	if not formatted then
		vim.notify(string.format("Failed to format buffer: %s", err or "unknown error"), vim.log.levels.ERROR)
		return
	end

	send_context(formatted)
end

function M.send_selection(line1, line2)
	local opts = {
		format = config.format,
		include_line_numbers = config.include_line_numbers,
		max_buffer_lines = config.max_buffer_lines,
	}

	local formatted, err
	if line1 and line2 then
		-- Use provided line range (from command)
		formatted, err = formatter.format_buffer(nil, {
			start_line = line1,
			end_line = line2,
		}, opts)
	else
		-- Fall back to visual marks
		formatted, err = formatter.format_selection(opts)
	end

	if not formatted then
		vim.notify(string.format("Failed to format selection: %s", err or "unknown error"), vim.log.levels.ERROR)
		return
	end

	send_context(formatted)
end

function M.send_diagnostics()
	local formatted = formatter.format_diagnostics(nil, {})
	if not formatted then
		vim.notify("No diagnostics to send", vim.log.levels.INFO)
		return
	end

	send_context(formatted)
end

function M.send_position()
	local formatted = formatter.format_position({ format = config.format })
	send_context(formatted)
end

function M.check_status()
	local status_parts = {}

	-- Check clipboard
	if vim.fn.has("mac") == 1 then
		table.insert(status_parts, "✓ Clipboard: pbcopy (macOS)")
	elseif vim.fn.executable("xclip") == 1 then
		table.insert(status_parts, "✓ Clipboard: xclip (Linux)")
	elseif vim.fn.executable("xsel") == 1 then
		table.insert(status_parts, "✓ Clipboard: xsel (Linux)")
	elseif vim.fn.has("win32") == 1 or vim.fn.has("wsl") == 1 then
		table.insert(status_parts, "✓ Clipboard: clip.exe (Windows/WSL)")
	else
		table.insert(status_parts, "✗ No clipboard command available")
	end

	table.insert(status_parts, "Format: " .. config.format)

	vim.notify(table.concat(status_parts, "\n"), vim.log.levels.INFO)
end

return M
