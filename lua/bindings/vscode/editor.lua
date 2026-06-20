--- VSCode style editor module
---   This module attempt to recreate the look and feel of the text editor as experienced in vscode.
--- @module "bindings.vscode.editor"

require("core.common")

-- [[ Appearnce ]]

local function toggle_boolean_property(prop)
  return not prop:get()
end

local function notify_prop_on_off(prop, desc, duration)
  vim.notify(desc .. (prop:get() and 'ON' or 'OFF'), "info", { timeout = duration or 5000 })
end

--- Toggle word wrap
maps(mode.edit.all, '<A-z>', function()
  vim.opt.wrap = toggle_boolean_property(vim.opt.wrap)
  notify_prop_on_off(vim.opt.wrap, 'Word wrap ')
end, "Toggle word wrapping at line length")

-- [[ Text editing ]]

--- Indentation
-- Indent in text
--   This keybining allows to indent a block of selected lines to be indented in by one level.
maps(mode.visual, '<Tab>', '>gv', "Indent selection in")
maps(mode.visual, '<S-Tab>', '<gv', "Indent selection out")

-- [[ Coding completion/definitions (LSP) ]]

--- Refactoring

maps(mode.edit.all, '<F2>', vim.lsp.buf.rename, "Rename symbol under cursor")

--- Inspection

maps(mode.edit.all, '<F12>', vim.lsp.buf.definition, "Go to symbol definition")

