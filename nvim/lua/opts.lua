local o = vim.o
local opt = vim.opt

-- UI
o.winborder = "rounded"

-- Tab length
opt.tabstop = 4
opt.softtabstop = 4
opt.shiftwidth = 4
opt.expandtab = true -- Replace tabs with spaces

-- Backup & Swap
opt.backup = false -- Don't create backup files
opt.writebackup = false -- Don't create backup before writing
opt.swapfile = false -- Don't create swap files
opt.undofile = true -- Persistent undo

-- Search
opt.ignorecase = true -- Case insensitive search
opt.smartcase = true -- Case sensitive if uppercase in search
opt.hlsearch = false -- Disable search highlighting.
opt.incsearch = true -- Enable incremental search.

-- Others
opt.mouse = nil -- Disable mouse
opt.relativenumber = true -- Relative line numbers
opt.showmode = false -- Don't show the mode
opt.inccommand = "split" -- preview substitutions live
opt.nu = true -- Enable absolute line numbering
opt.signcolumn = "yes" -- Reserve space for diagnostic icons
opt.cursorline = true -- Highlight current line
opt.scrolloff = 10 -- Keep 10 lines above/below cursor
opt.sidescrolloff = 8 -- Keep 8 columns left/right of cursor
opt.guicursor = ""
opt.smartindent = true
opt.wrap = false
