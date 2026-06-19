--- VSCode style file manipulation module
---   This module attempts to provide key bindings that look and feel similar to those experienced in vscode.
--- @module "bindings.vscode.files"

require("core.common")

-- [[ Opening files ]]

--- Open and write buffers (save files)
maps(mode.edit.all, '<C-n>', function()
   vim.cmd('tab split')
   vim.cmd('enew')
end, "New untitled buffer")

-- [[ Saving files ]]

-- Write (save) the current buffer
maps(mode.edit.all, '<C-s>', function() vim.cmd('w') end, "Write (save) the current buffer")

