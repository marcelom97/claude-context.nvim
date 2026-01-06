local M = {}

function M.setup(claude_context)
	vim.api.nvim_create_user_command("ClaudeContextBuffer", function()
		claude_context.send_buffer()
	end, {
		desc = "Send current buffer to Claude Code terminal",
	})

	vim.api.nvim_create_user_command("ClaudeContextSelection", function(opts)
		claude_context.send_selection(opts.line1, opts.line2)
	end, {
		desc = "Send visual selection to Claude Code terminal",
		range = true,
	})

	vim.api.nvim_create_user_command("ClaudeContextDiagnostics", function()
		claude_context.send_diagnostics()
	end, {
		desc = "Send diagnostics to Claude Code terminal",
	})

	vim.api.nvim_create_user_command("ClaudeContextPosition", function()
		claude_context.send_position()
	end, {
		desc = "Send cursor position to Claude Code terminal",
	})

	vim.api.nvim_create_user_command("ClaudeContextStatus", function()
		claude_context.check_status()
	end, {
		desc = "Check bridge server status",
	})
end

return M
