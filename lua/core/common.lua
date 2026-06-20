--- Common global functions for every segment
--- @module "core.common"

--- Table that contains combinations of vim modes.
mode = {
  normal = 'n',
  insert = 'i',
  visual = 'v',
  terminal = 't',
  select = { 'v', 's' },
  edit = {
    action = { 'n', 'i' },
    all = { 'n', 'i', 'v' },
  }
}

--- Alias for mapping keys with noremap and silent attributes.
---@param mode (string | string[]) The mode(s) in which the keys will be mapped to. 
---@param keys string The sequence of keys to map to the command.
---@param cmd (string | function) The command executed when the sequence of keys is pressed.
---@param desc string? (optional) A description for the command. 
normaps = function(mode, keys, cmd, desc)
  vim.keymap.set(mode, keys, cmd, { noremap = true, silent = true, desc = desc, })
end

--- Alias for mapping keys with silent attribute.
---@param mode (string | string[]) The mode(s) in which the keys will be mapped to. 
---@param keys string The sequence of keys to map to the command.
---@param cmd (string | function) The command executed when the sequence of keys is pressed.
---@param desc string? (optional) A description for the command. 
maps = function(mode, keys, cmd, desc)
  vim.keymap.set(mode, keys, cmd, { noremap = false, silent = true, desc = desc, })
end

--- Alias for mapping keys with expr and silent attribute.
---@param mode (string | string[]) The mode(s) in which the keys will be mapped to. 
---@param keys string The sequence of keys to map to the command.
---@param cmd (string | function) The command executed when the sequence of keys is pressed.
---@param desc string? (optional) A description for the command. 
mapes = function(mode, keys, cmd, desc)
  vim.keymap.set(mode, keys, cmd, { expr = true, silent = true, desc = desc, })
end

--- Deletes a key mapping if the mapping exists.
---@param mode (string | string[]) The mode(s) in which the keys are be mapped. 
---@param keys string The sequence of keys mapped to the command.
unmap = function(mode, keys)
  if vim.fn.maparg(keys, mode) ~= '' then
    vim.keymap.del(mode, keys)
  end
end

