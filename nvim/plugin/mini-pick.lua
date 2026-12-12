vim.pack.add({
    { src = "https://github.com/echasnovski/mini.pick" },
})

local function pick()
    if not MiniPick then
        require("mini.pick").setup()
    end

    return MiniPick
end

vim.keymap.set("n", "<leader>ff", function() pick().builtin.files() end, { desc = "Find File" })
vim.keymap.set("n", "<leader>ft", function() pick().builtin.grep_live() end, { desc = "Find Text" })
vim.keymap.set("n", "<leader>fb", function() 
    local wipeout_cur = function()
        vim.api.nvim_buf_delete(pick().get_picker_matches().current.bufnr, { force = true })
    end

    local buffer_mappings = { wipeout = { char = "<C-d>", func = wipeout_cur } }

    pick().builtin.buffers({}, { mappings = buffer_mappings })
end, { desc = "Find Buffer" })
