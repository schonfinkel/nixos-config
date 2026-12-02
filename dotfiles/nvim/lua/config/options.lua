local opt = vim.opt

-- Swap/backup/beep hygiene
opt.swapfile = false
opt.backup = false
opt.writebackup = false
opt.errorbells = false
opt.wrap = false

-- Performance
opt.lazyredraw = true
opt.shell = "zsh"

-- Colors
opt.termguicolors = true

-- Undo files
opt.undofile = true

-- Indentation
opt.smartindent = true
opt.tabstop = 4
opt.shiftwidth = 4
opt.shiftround = true
opt.expandtab = true
opt.scrolloff = 8

-- Clipboard
opt.clipboard = "unnamedplus"

-- UI
opt.cursorline = true
opt.relativenumber = true
opt.number = true

-- Avoid the viminfo file
opt.viminfo = ""
opt.viminfofile = "NONE"

-- Per-project .nvim.lua files (DAP/build overrides). Only open trusted repos.
opt.exrc = true

-- Search / editing quality of life
opt.hlsearch = true
opt.ignorecase = true
opt.incsearch = true
opt.inccommand = "split"
opt.splitbelow = true
opt.splitright = true
opt.ttimeoutlen = 5
opt.smartcase = true

opt.compatible = false
opt.hidden = true
opt.shortmess = "atI"
