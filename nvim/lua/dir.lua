vim.keymap.set("n", "<leader>d", "<cmd>edit %:p:h<cr>", { desc = "Open parent directory" })
vim.keymap.set("n", "<leader>D", "<cmd>edit .<cr>", { desc = "Open working directory" })

vim.api.nvim_create_autocmd("FileType", {
    pattern = "directory",
    callback = function(ev)
        vim.keymap.set("n", "r", function()
            if vim.bo.filetype == "directory" then
                vim.cmd.edit()
            else 
                vim.api.nvim_feedkeys("r", "n", false)
            end
        end,
        { buffer = ev.buf, desc = "Refresh Directory" })
    end
})
