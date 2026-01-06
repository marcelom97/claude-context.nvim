# claude-context.nvim

Send Neovim buffer context to Claude Code via clipboard.

## Installation

```lua
{
  'marcelom97/claude-context.nvim',
  config = function()
    require('claude-context').setup({
      format = 'mention', -- or 'markdown'
    })
  end,
  keys = {
    { '<leader>ccb', '<cmd>ClaudeContextBuffer<cr>', desc = 'Copy buffer' },
    { '<leader>ccs', ':ClaudeContextSelection<cr>', mode = 'v', desc = 'Copy selection' },
    { '<leader>ccd', '<cmd>ClaudeContextDiagnostics<cr>', desc = 'Copy diagnostics' },
    { '<leader>ccp', '<cmd>ClaudeContextPosition<cr>', desc = 'Copy position' },
  },
}
```

## Usage

1. Select code in Neovim (visual mode)
2. Press `<leader>ccs`
3. Switch to Claude terminal
4. Paste with `Cmd+V` (macOS) or `Ctrl+V` (Linux)

## Format Options

**Mention** (recommended):
```lua
format = 'mention'
```
Output: `@path/to/file.lua:10-15`

**Markdown**:
```lua
format = 'markdown'
```
Output:
```markdown
[Buffer: path/to/file.lua:10-15]
```lua
  10 | local x = 10
  11 | return x
```
```

## Commands

| Command | Description |
|---------|-------------|
| `:ClaudeContextBuffer` | Copy entire buffer |
| `:ClaudeContextSelection` | Copy visual selection |
| `:ClaudeContextDiagnostics` | Copy LSP diagnostics |
| `:ClaudeContextPosition` | Copy cursor position |
| `:ClaudeContextStatus` | Check clipboard availability |

## Requirements

- Neovim >= 0.8
- Clipboard command: `pbcopy` (macOS), `xclip`/`xsel` (Linux), `clip.exe` (Windows/WSL)

## Troubleshooting

**Linux users** - Install clipboard tool:
```bash
sudo apt install xclip  # or xsel
```

## License

MIT
