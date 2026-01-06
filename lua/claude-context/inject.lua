local M = {}

local function get_clipboard_command()
	if vim.fn.has("mac") == 1 then
		return { "pbcopy" }
	elseif vim.fn.executable("xclip") == 1 then
		return { "xclip", "-selection", "clipboard" }
	elseif vim.fn.executable("xsel") == 1 then
		return { "xsel", "--clipboard", "--input" }
	elseif vim.fn.has("win32") == 1 or vim.fn.has("wsl") == 1 then
		return { "clip.exe" }
	end
	return nil
end

function M.inject_to_terminal(text)
	local clipboard_cmd = get_clipboard_command()

	if not clipboard_cmd then
		vim.notify("✗ No clipboard command available", vim.log.levels.ERROR)
		return false
	end

	vim.fn.system(clipboard_cmd, text)

	if vim.v.shell_error == 0 then
		vim.notify("✓ Context copied to clipboard - paste with Cmd+V", vim.log.levels.INFO)
		return true
	else
		vim.notify("✗ Failed to copy to clipboard", vim.log.levels.ERROR)
		return false
	end
end

return M
