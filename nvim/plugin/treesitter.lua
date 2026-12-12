vim.pack.add({
    { src = "https://github.com/nvim-treesitter/nvim-treesitter", name = "treesitter", version = "main" },
})

vim.api.nvim_create_autocmd('FileType', {
  pattern = { '*' },
  callback = function() pcall(vim.treesitter.start) end,
})
