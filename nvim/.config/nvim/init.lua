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
    vim.hl.on_yank()
  end,
})

require 'custom.keymaps'

-- [[ lazy.nvim ]]
local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
  local out = vim.fn.system { 'git', 'clone', '--filter=blob:none', '--branch=stable', 'https://github.com/folke/lazy.nvim.git', lazypath }
  if vim.v.shell_error ~= 0 then
    error('Error cloning lazy.nvim:\n' .. out)
  end
end
vim.opt.rtp:prepend(lazypath)

require('lazy').setup({
  { -- git signs in the gutter
    'lewis6991/gitsigns.nvim',
    opts = {
      signs = {
        add = { text = '+' },
        change = { text = '~' },
        delete = { text = '_' },
        topdelete = { text = '‾' },
        changedelete = { text = '~' },
      },
    },
  },

  { -- pending keybinds popup
    'folke/which-key.nvim',
    event = 'VimEnter',
    opts = {
      icons = { mappings = vim.g.have_nerd_font, keys = vim.g.have_nerd_font and {} or {
        Up = '<Up> ', Down = '<Down> ', Left = '<Left> ', Right = '<Right> ',
        C = '<C-…> ', M = '<M-…> ', D = '<D-…> ', S = '<S-…> ',
        CR = '<CR> ', Esc = '<Esc> ', NL = '<NL> ', BS = '<BS> ', Space = '<Space> ', Tab = '<Tab> ',
        ScrollWheelDown = '<ScrollWheelDown> ', ScrollWheelUp = '<ScrollWheelUp> ',
      } },
      spec = {
        { '<leader>s', group = '[S]earch' },
      },
    },
  },

  { -- fuzzy finder
    'ibhagwan/fzf-lua',
    event = 'VimEnter',
    config = function()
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
    end,
  },

  { -- small independent modules
    'echasnovski/mini.nvim',
    config = function()
      require('mini.ai').setup { n_lines = 500 } -- better a/i textobjects
      require('mini.cursorword').setup() -- underline word under cursor
      local statusline = require 'mini.statusline'
      statusline.setup { use_icons = vim.g.have_nerd_font }
      statusline.section_location = function()
        return '%2l:%-2v'
      end
    end,
  },

  { -- syntax highlighting
    'nvim-treesitter/nvim-treesitter',
    build = ':TSUpdate',
    main = 'nvim-treesitter.configs',
    opts = {
      ensure_installed = { 'bash', 'c', 'diff', 'html', 'lua', 'luadoc', 'markdown', 'markdown_inline', 'query', 'vim', 'vimdoc' },
      auto_install = true,
      highlight = { enable = true },
      indent = { enable = true },
    },
    config = function(_, opts)
      require('nvim-treesitter.configs').setup(opts)
      vim.api.nvim_create_autocmd('FileType', {
        pattern = 'markdown',
        callback = function()
          vim.treesitter.stop()
        end,
      })
    end,
  },

  { import = 'custom.plugins' },
}, {
  ui = {
    icons = vim.g.have_nerd_font and {} or {
      cmd = '⌘', config = '🛠', event = '📅', ft = '📂', init = '⚙', keys = '🗝', plugin = '🔌',
      runtime = '💻', require = '🌙', source = '📄', start = '🚀', task = '📌', lazy = '💤 ',
    },
  },
})
