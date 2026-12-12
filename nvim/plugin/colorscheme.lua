vim.pack.add({ 
    { src = "https://github.com/ribru17/bamboo.nvim" },
})

require("bamboo").setup({ style = "light" })

vim.o.background = "light"
vim.cmd.colorscheme("bamboo")
