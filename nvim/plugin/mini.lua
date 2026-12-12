vim.pack.add({
    { src = "https://github.com/nvim-mini/mini.splitjoin" },
    { src = "https://github.com/nvim-mini/mini.surround" },
}, { load = false })

local function load_mini_plugins()
    local plugins = { "mini.splitjoin", "mini.surround" }

    for _, plugin in ipairs(plugins) do
        -- Install plugin if it is not available
        vim.cmd.packadd(plugin)

        -- Load plugin in runtimepath
        local ok, err = pcall(function()
            require(plugin).setup({})
        end)
        if not ok then
            vim.notify(("FAIL %s: %s"):format(plugin, err), vim.log.levels.ERROR)
        end
    end
end

vim.api.nvim_create_autocmd("UIEnter", {
    once = true,
    callback = function()
        vim.schedule(load_mini_plugins)
    end
})
