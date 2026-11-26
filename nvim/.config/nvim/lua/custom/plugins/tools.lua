-- small plugins without much config
return {
  'tpope/vim-sleuth', -- detect tabstop and shiftwidth automatically
  'towolf/vim-helm',
  { 'kylechui/nvim-surround', version = '*', opts = {} }, -- ys( / cs]( / ds"
  { 'lukas-reineke/indent-blankline.nvim', main = 'ibl', opts = {} },
  { 'folke/ts-comments.nvim', event = 'VeryLazy', opts = {} }, -- better gc commentstrings (e.g. terraform)
  {
    'jinh0/eyeliner.nvim', -- f/t jump highlights
    opts = { highlight_on_key = true, dim = true },
  },
  {
    'iamcco/markdown-preview.nvim',
    cmd = { 'MarkdownPreviewToggle', 'MarkdownPreview', 'MarkdownPreviewStop' },
    ft = { 'markdown' },
    build = function()
      vim.cmd [[Lazy load markdown-preview.nvim]]
      vim.fn['mkdp#util#install']()
    end,
  },
}
