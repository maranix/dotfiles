local g = vim.g

-- Leader
g.mapleader = vim.keycode("<space>")
g.maplocalleader = "\\"

-- Move lines up and down
vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")

-- Keep the cursor in place while joining lines
vim.keymap.set("n", "J", "mzJ`z")

-- Scroll up & down inside the buffer while keeping the cursor in middle
vim.keymap.set("n", "<C-p>", "<C-d>zz")
vim.keymap.set("n", "<C-n>", "<C-u>zz")

-- Show search results while keeping the cursor in middle
vim.keymap.set("n", "n", "nzzzv")
vim.keymap.set("n", "N", "Nzzzv")

vim.keymap.set({ "n", "v" }, "<leader>y", [["+y]]) -- Yank current line to system clipboard (`current` here refers to the line our cursor is currently on)
vim.keymap.set("n", "<leader>Y", [["+Y]]) -- Yanks highlighted line to system clipboard

-- next greatest remap ever : asbjornHaland
-- delete but don't copy
vim.keymap.set({ "n", "v" }, "<leader>d", [["_d]])

-- Search & replace in the entire buffer
vim.keymap.set("n", "<leader>s", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]])
