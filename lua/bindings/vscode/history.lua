--- VSCode style history module
---   This module attempts to recreate the Undo/Redo changes look and feel as experienced in vscode.
--- @module "bindings.vscode.history"

require("core.common")

--- Undo latest change
--  Default Ctrl/Cmd+z
--   This binding allows to revert changes from any editing mode.
maps(mode.edit.all, '<C-z>', vim.cmd.undo, "Undo latest change")

--- Redo latest change
--  Default Ctrl/Cmd+y, Ctrl/Cmd+Shift+Z
--    This binding allwos to redo previously undone changes from any editing mode.
maps(mode.edit.all, '<C-y>', vim.cmd.redo, "Redo latest undone change")
maps(mode.edit.all, '<C-S-z>', vim.cmd.redo, "Redo latest undone change")

