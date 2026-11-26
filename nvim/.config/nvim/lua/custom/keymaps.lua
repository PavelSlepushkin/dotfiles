-- Ctrl-s for save
vim.keymap.set('n', '<C-s>', ':w<CR>')
vim.keymap.set('i', '<C-s>', '<Esc>:w<CR>')

-- search / replace inside visual selection
vim.keymap.set('x', '<Leader>/', '<Esc>/\\%V', { desc = 'Search in visual block' })
vim.keymap.set('x', '<Leader>r', [[:s/\%V]], { desc = '[R]eplace in visual block' })

-- move visual block with J/K or Shift-arrows
vim.keymap.set('v', 'J', ":m '>+1<CR>gv=gv")
vim.keymap.set('v', 'K', ":m '<-2<CR>gv=gv")
vim.keymap.set('v', '<S-Down>', ":m '>+1<CR>gv=gv")
vim.keymap.set('v', '<S-Up>', ":m '<-2<CR>gv=gv")
-- cursor up/down in insert mode leaves insert mode
vim.keymap.set('i', '<Down>', '<Esc><Down>')
vim.keymap.set('i', '<Up>', '<Esc><Up>')

-- keep cursor centered
vim.keymap.set('n', '<C-d>', '<C-d>zz')
vim.keymap.set('n', '<C-u>', '<C-u>zz')
vim.keymap.set('n', 'n', 'nzzzv')
vim.keymap.set('n', 'N', 'Nzzzv')

-- yank into system clipboard
vim.keymap.set({ 'n', 'v' }, 'y', '"+y')

vim.keymap.set('n', '<leader>t', function()
  vim.o.rnu = not vim.o.rnu
end, { desc = '[T]oggle relative line numbers' })

-- save on focus lost / leaving buffer
vim.api.nvim_create_autocmd({ 'BufLeave', 'FocusLost' }, {
  callback = function()
    if vim.bo.modified and not vim.bo.readonly and vim.fn.expand '%' ~= '' and vim.bo.buftype == '' then
      vim.cmd 'silent update'
    end
  end,
})
