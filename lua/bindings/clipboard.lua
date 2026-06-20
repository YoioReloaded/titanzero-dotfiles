--- System clipboard style Copy/Paste
---   This module attempts to replicate the widely used "Ctrl+c/Ctrl+v" mechanism for copy-pasting to and from the system clipboard.
--- @module "bindings.clipboard"

require("core.common")

--- Saves the current line into a register.
--- @param register string? The register identifier in which the line will be saved (Defaults to '+')
local function line_copy(register)
  vim.fn.setreg(register or '+', vim.fn.getline('.'))
end

--- Removes the current line from the buffer.
--- @param callback function? A callback executed after the operation has completed successfully.
--- @return integer Line The line number that will be removed from the buffer.
--- @usage
---   remove_line(function(line_number) print("Removed line: " .. line_number) end) 
local function remove_line(callback)
  local line = vim.fn.line('.')
  vim.schedule(function()
    vim.api.nvim_buf_set_lines(0, line-1, line, false, {})
    if callback then callback(line) end
  end)
  return line
end

--- Inserts lines from a register after the current cursor position.
--- @param register string? The register identifier in which the lines are stored (Defaults to '+')
local function content_paste(register)
  local lines = vim.split(vim.fn.getreg(register or '+'), '\n')
  vim.api.nvim_put(
      lines,
      "c", -- put character-wise
      false, -- put before the cursors
      true -- treat it like insert mode (will trigger auto-indent)
  )
end

--- Highlights a whole line for a specified duration.
--- @param line_number integer The line of the number to be highlighted
--- @param duration integer The duration of the highlight in milliseconds
--- @param buffer integer? (optional) The number of the buffer in which the line is (Defaults to 0, the current buffer)
local function line_highlight(line_number, duration, buffer)
  local ns = vim.api.nvim_create_namespace("copy_highlight")
  vim.api.nvim_buf_add_highlight(
    buffer or 0, -- Current buffer
    ns,
    "IncSearch",
    line_number - 1, -- Line number is 0 indexed
    0, -1 -- From first column (0) to the last (-1)
  )

  -- Remove the highlight after a set amount of time
  vim.defer_fn(function()
    vim.api.nvim_buf_clear_namespace(0, ns, line_number - 1, line_number)
  end, duration or 150)
end

--- Copy to clipboard
--  Default: Ctrl/Cmd+c

-- Copy current line when nothing is selected
--   This mapping will copy the whole line where the cursors is in the current buffer.
--   It works both in NORMAL and INSERT mode without switching, this means you can copy lines while remaining in the current mode you are in.
mapes(mode.edit.action, '<C-c>', function()
  line_copy()
  line_highlight(vim.fn.line('.'))
end, "Copy current line to system clipboard")

-- Copy current selection
--   This mapping will copy the current selection to the system clipboard.
--   It works in all VISUAL and SELECTION modes.
maps(mode.select, '<C-c>', '"+y', "Copy selection to system clipboard")

--- Paste from clipboard
--  Default: Ctrl/Cmd+v

-- Paste the system clipboard latest entry in place
--   This mapping will paste the latest copied text of the system clipboard before the current cursor position.
--   This works in both NORMAL and INSERT mode without switching,
maps(mode.edit.action, '<C-v>', content_paste, "Paste latest selection from system clipboard")

-- Replace selection with the latest system clipboard content
--BUG Not the behaviour I wanted doesn't allow to paste multiple times the same contente as it pollutes the register ...
maps(mode.select, '<C-v>', '"+p', "Paste latest selection from system clipboard in place of selection")

--- Cut to clipboard
--  Default:
--    any -> Ctrl/Cmd+x
--    single line -> Shift+Del

-- Cut current line when nothing is selected
--   This mapping will cut the whole line where the cursors is in the current buffer.
--   It works both in NORMAL and INSERT mode without switching, this means you can copy lines while remaining in the current mode you are in.
mapes(mode.edit.action, '<C-x>', function()
  line_copy()
  remove_line(function (ln) vim.notify('Cut line #' .. ln) end)
end, "Cut current line to system clipboard")

-- Cut current selection
--   This mapping will cut the current selection to the system clipboard.
--   It works in all VISUAL and SELECTION modes.
maps(mode.select, '<C-x>', '"+d', "Copy selection to system clipboard")

-- Copy on delete of the current line when nothing is selected
--   This mapping will copy the whole line where the cursor is, while removing it from the buffer.
mapes(mode.edit.action, '<S-Del>', function()
    line_copy()
    remove_line(function (ln) vim.notify('Copied deleted line #' .. ln) end)
end, "Copy on delete current line to system clipboard")

