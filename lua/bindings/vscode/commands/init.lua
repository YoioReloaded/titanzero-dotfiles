--- VSCode style command key chords
---   This module attempts to collect and recreate the Ctrl+k initiated key chords commands, as experienced in vscode.
--- @module "bindings.vscode.commands"

require("core.common")

Key_chord_initiator='<C-k>'
-- Key chord initiator
--   Default: (Ctrl/Cmd+K)
maps({ 'n', 'i', 'v', 's' }, Key_chord_initiator, function() vim.notify(Key_chord_initiator .. ' was pressed. Waiting for the second key of chord...', 'info') end, "Begin command chord")

--- [[ Buffers ]]

-- Source current buffer
maps(mode.edit.all, Key_chord_initiator .. '<C-k>', function()
  local bufnr = vim.api.nvim_get_current_buf()
  local filename = vim.api.nvim_buf_get_name(bufnr)
  vim.cmd.source(filename)
  vim.notify('Sourced [' .. bufnr .. '] \'' .. filename .. '\'')
end, "Sources the current buffer")

