-- Autocommands User-defined
vim.api.nvim_create_user_command('PackUpdate', function()
  vim.pack.update()
end, {})

do
  -- [[ Basic Autocommands ]]
  -- See: `:help lua-guide-autocommands`
  
  -- Inspired by: 'https://github.com/nvim-lua/kickstart.nvim/blob/f0a2108ed51547793c758d9318bad94f242b22e5/init.lua#L249'
  -- Hihglight when yanking (copying) text
  --   This is useful to visually recognize what chunck of thext is being yanked (copied).
  -- Example: In normal mode, to yank (copy) the paragraph currently under the cursor, try the sequence `yap`.
  -- See `:help vim.hl.on_yank()`
  vim.api.nvim_create_autocmd('TextYankPost', {
    desc = 'Highlight when yanking (copying) text',
    group = vim.api.nvim_create_augroup('Hihglight-yank', { clear = true }),
    callback = function() vim.hl.on_yank() end,
  })

end
