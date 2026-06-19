--- VSCode style selection bindings:
--- This module attempts to recreate the look and feel of selection as experienced in vscode.
--- @module "bindings.vscode.selection"

local cur = require("core.cursor")

--- Enters visual selection mode
local function begin_selection()
  local m = vim.api.nvim_get_mode().mode
  if m == mode.insert then
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes('<C-o>', true, false, true), 'n', true)
  end
  vim.cmd("normal! v")
end

--- Exit visual selection mode
local function complete_selection()
  local m = vim.api.nvim_get_mode().mode
  if m ~= mode.normal then
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes('<Esc>', true, false, true), 'n', true)
  end
  vim.cmd("normal! <Esc>")
end

-- [[ Selection ]]

--- Select all text
--  Default: Ctrl/Cmd+a
--    This binding selects all the text in the current buffer
maps(mode.edit.all, '<C-a>', function ()
  cur.move.buffer.first()
  vim.cmd("normal! v")
  cur.move.buffer.last()
end, "Select all")

--- Moving cursor around using arrow keys in VISUAL mode
maps(mode.visual, '<Up>', '<Esc>kv', "Move up without selecting in visual mode")
maps(mode.visual, '<Right>', '<Esc>lv', "Move right without selecting in visual mode")
maps(mode.visual, '<Down>', '<Esc>jv', "Move down without selecting in visual mode")
maps(mode.visual, '<Left>', '<Esc>hv', "Move left without selecting in visual mode")

--- Use Shift+<arrow key> to start seletion in without escaping INSERT or NORMAL mode

local function movesel(direction)
  return function ()
    local pos = cur.calculate[direction]()
    vim.api.nvim_win_set_cursor(0, { pos.line, pos.column-1, })
  end
end

local function beginsel(direction)
  return function ()
    begin_selection()
    movesel(direction)()
  end
end

--- Select text using Shift+<arrow_key>

unmap(mode.visual, '<S-Up>')
unmap(mode.visual, '<S-Right>')
unmap(mode.visual, '<S-Down>')
unmap(mode.visual, '<S-Left>')

normaps(mode.edit.action, '<S-Up>', beginsel('up'), "Begin select the line above the cursor")
normaps(mode.edit.action, '<S-Right>', beginsel('right'), "Begin select the character to the right of the cursor")
normaps(mode.edit.action, '<S-Down>', beginsel('down'), "Begin select the line beneath the cursor")
normaps(mode.edit.action, '<S-Left>', beginsel('left'), "Begin select the character to the left of the cursor")
maps(mode.visual, '<S-Up>', movesel('up'), "Select the line above the cursor")
maps(mode.visual, '<S-Right>',movesel('right'), "Select the character to the right of the cursor")
maps(mode.visual, '<S-Down>',movesel('down'), "Select the line below the cursor")
maps(mode.visual, '<S-Left>',movesel('left'), "Select the character to the left of the cursor")

