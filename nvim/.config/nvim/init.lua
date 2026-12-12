-- Originally based on kickstart.nvim, trimmed down: no LSP / mason / formatters.

vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
vim.g.have_nerd_font = false

-- [[ Options ]]
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.mouse = 'a'
vim.opt.showmode = false -- shown in statusline
vim.opt.clipboard = '' -- no implicit clipboard; `y` yanks to "+ (see custom/keymaps.lua)
vim.opt.breakindent = true
vim.opt.undofile = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.signcolumn = 'yes'
vim.opt.updatetime = 250
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }
vim.opt.inccommand = 'split'
vim.opt.cursorline = true
vim.opt.scrolloff = 8
vim.opt.wildmode = 'longest,list,full' -- bash-like tab completion
vim.opt.termguicolors = true

-- [[ Basic keymaps / autocmds ]]
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })
-- <C-h/j/k/l> window navigation is provided by nvim-tmux-navigation

vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking text',
  group = vim.api.nvim_create_augroup('highlight-yank', { clear = true }),
  callback = function()
    vim.hl.hl_op({
      higroup = "IncSearch",
      timeout = 200,
    })
  end,
})

require 'custom.keymaps'

-- [[ Plugins (vim.pack) ]]
vim.api.nvim_create_autocmd('PackChanged', {
  group = vim.api.nvim_create_augroup('pack-hooks', { clear = true }),
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if kind ~= 'install' and kind ~= 'update' then
      return
    end
    if name == 'nvim-treesitter' then
      if not ev.data.active then
        vim.cmd.packadd 'nvim-treesitter'
      end
      vim.cmd 'TSUpdate'
    elseif name == 'markdown-preview.nvim' then
      if not ev.data.active then
        vim.cmd.packadd 'markdown-preview.nvim'
      end
      vim.fn['mkdp#util#install']()
    end
  end,
})

local gh = function(x)
  return 'https://github.com/' .. x
end

vim.pack.add {
  gh 'sainnhe/everforest',
  gh 'lewis6991/gitsigns.nvim',
  gh 'folke/which-key.nvim',
  gh 'ibhagwan/fzf-lua',
  gh 'echasnovski/mini.nvim',
  gh 'nvim-treesitter/nvim-treesitter',
  gh 'rafamadriz/friendly-snippets',
  { src = gh 'saghen/blink.cmp', version = vim.version.range '*' }, -- release tag => prebuilt binaries
  gh 'stevearc/conform.nvim',
  gh 'alexghergh/nvim-tmux-navigation',
  gh 'tpope/vim-sleuth', -- detect tabstop and shiftwidth automatically
  gh 'towolf/vim-helm',
  { src = gh 'kylechui/nvim-surround', version = vim.version.range '*' }, -- ys( / cs]( / ds"
  gh 'lukas-reineke/indent-blankline.nvim',
  gh 'folke/ts-comments.nvim', -- better gc commentstrings (e.g. terraform)
  gh 'jinh0/eyeliner.nvim', -- f/t jump highlights
  gh 'iamcco/markdown-preview.nvim',
  gh 'tpope/vim-fugitive',
  -- gh 'tpope/vim-rhubarb',
  -- gh 'sindrets/diffview.nvim',
}

-- [[ Plugin configuration ]]
vim.cmd.colorscheme 'everforest'

require('gitsigns').setup {
  signs = {
    add = { text = '+' },
    change = { text = '~' },
    delete = { text = '_' },
    topdelete = { text = '‾' },
    changedelete = { text = '~' },
  },
}

require('which-key').setup {
  icons = {
    mappings = vim.g.have_nerd_font,
    keys = vim.g.have_nerd_font and {} or {
      Up = '<Up> ', Down = '<Down> ', Left = '<Left> ', Right = '<Right> ',
      C = '<C-…> ', M = '<M-…> ', D = '<D-…> ', S = '<S-…> ',
      CR = '<CR> ', Esc = '<Esc> ', NL = '<NL> ', BS = '<BS> ', Space = '<Space> ', Tab = '<Tab> ',
      ScrollWheelDown = '<ScrollWheelDown> ', ScrollWheelUp = '<ScrollWheelUp> ',
    },
  },
  spec = {
    { '<leader>s', group = '[S]earch' },
  },
}

do
  local fzf = require 'fzf-lua'
  fzf.setup {
    'default-title',
    winopts = { backdrop = 95 }, -- 100 = no dimming layer behind the picker
  }
  fzf.register_ui_select()

  local map = function(lhs, rhs, desc)
    vim.keymap.set('n', lhs, rhs, { desc = desc })
  end
  map('<leader>sh', fzf.helptags, '[S]earch [H]elp')
  map('<leader>sk', fzf.keymaps, '[S]earch [K]eymaps')
  map('<leader>sf', fzf.files, '[S]earch [F]iles')
  map('<leader>sw', fzf.grep_cword, '[S]earch current [W]ord')
  map('<leader>sg', fzf.live_grep, '[S]earch by [G]rep')
  map('<leader>sr', fzf.resume, '[S]earch [R]esume')
  map('<leader>s.', fzf.oldfiles, '[S]earch Recent Files')
  map('<leader><leader>', fzf.buffers, '[ ] Find existing buffers')
  map('<leader>/', fzf.blines, '[/] Fuzzy search in current buffer')
  map('<leader>s/', fzf.lines, '[S]earch [/] in Open Buffers')
  map('<leader>sn', function()
    fzf.files { cwd = vim.fn.stdpath 'config' }
  end, '[S]earch [N]eovim files')
end

require('mini.ai').setup { n_lines = 500 } -- better a/i textobjects
require('mini.cursorword').setup() -- underline word under cursor
do
  local statusline = require 'mini.statusline'
  statusline.setup { use_icons = vim.g.have_nerd_font }
  statusline.section_location = function()
    return '%2l:%-2v'
  end
end

-- nvim-treesitter (main) only installs parsers (needs tree-sitter-cli); highlighting and
-- indent are enabled here. A missing parser is installed and used from the next open.
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('treesitter-start', { clear = true }),
  callback = function(ev)
    if pcall(vim.treesitter.start) then
      vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    else
      local lang = vim.treesitter.language.get_lang(ev.match)
      if vim.list_contains(require('nvim-treesitter').get_available(), lang) then
        require('nvim-treesitter').install(lang)
      end
    end
  end,
})

---@module 'blink.cmp'
---@type blink.cmp.Config
require('blink.cmp').setup {
  keymap = { preset = 'default' },
  appearance = { use_nvim_cmp_as_default = true, nerd_font_variant = 'mono' },
  sources = { default = { 'path', 'snippets', 'buffer' } },
}

require('conform').setup {
  notify_on_error = false,
  format_on_save = { timeout_ms = 1000 },
  formatters_by_ft = {
    terraform = { 'terraform_fmt' },
    ['terraform-vars'] = { 'terraform_fmt' },
    hcl = { 'terraform_fmt' },
  },
}
vim.keymap.set('', '<leader>f', function()
  require('conform').format { async = true }
end, { desc = '[F]ormat buffer' })

do
  local nvim_tmux_nav = require 'nvim-tmux-navigation'
  nvim_tmux_nav.setup {
    disable_when_zoomed = true, -- defaults to false
  }
  vim.keymap.set('n', '<C-h>', nvim_tmux_nav.NvimTmuxNavigateLeft)
  vim.keymap.set('n', '<C-j>', nvim_tmux_nav.NvimTmuxNavigateDown)
  vim.keymap.set('n', '<C-k>', nvim_tmux_nav.NvimTmuxNavigateUp)
  vim.keymap.set('n', '<C-l>', nvim_tmux_nav.NvimTmuxNavigateRight)
  vim.keymap.set('n', '<C-\\>', nvim_tmux_nav.NvimTmuxNavigateLastActive)
  vim.keymap.set('n', '<C-Space>', nvim_tmux_nav.NvimTmuxNavigateNext)
end

require('nvim-surround').setup {}
require('ibl').setup {}
require('ts-comments').setup {}
require('eyeliner').setup { highlight_on_key = true, dim = true }
