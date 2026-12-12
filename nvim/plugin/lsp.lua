vim.pack.add({
  { src = "https://github.com/neovim/nvim-lspconfig" },
  { src = "https://github.com/rafamadriz/friendly-snippets" },
  { src = 'https://github.com/nvim-mini/mini.snippets', version = 'stable' },
  { src = 'https://github.com/nvim-mini/mini.pick', version = 'stable' },
})

-- Snippets
local gen_loader = require("mini.snippets").gen_loader
require("mini.pick").setup() -- filtering and fuzzy matching
require("mini.snippets").setup({
  snippets = {
    gen_loader.from_lang({
        lang_patterns = {
            dart = { "dart.json", "frameworks/flutter.json" }
        },
    }),
  },
})

-- Completion
vim.cmd[[set completeopt+=menuone,noselect,popup]]
vim.keymap.set("i", "<c-space>", function()
    vim.lsp.completion.get()
end)

-- Diagnostics
vim.diagnostic.config({
	virtual_text = true,
})

vim.lsp.enable("dartls")

local function create_auto_format_group(ev, client)
    vim.api.nvim_create_autocmd("BufWritePre", {
        group = vim.api.nvim_create_augroup("my.lsp", { clear= false }),
        buffer = ev.buf,
        callback = function()
            local supports_formatting = client:supports_method("textDocument/formatting")
            local supports_enhanced_formatting = client:supports_method("textDocument/willSaveWaitUntil")

            if not supports_formatting then
                return
            end

            if supports_enhanced_formatting and client.name ~= "dartls" then
                return
            end

            vim.lsp.buf.format({ bufnr = ev.buf, id = client.id, timeout_ms = 3000 })
        end,
    })
end

vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("my.lsp"),
    callback = function(ev)
        local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))

        if client:supports_method("textDocument/completion") then
            vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
        end

        -- Remove default keymaps, which are going to be overriden in the next step
        for _, lhs in ipairs({ "gra", "gri", "grn", "grr", "grt", "grx" }) do
            pcall(vim.keymap.del, { "n", "x" }, lhs)
        end

        vim.keymap.set({ "n", "x" }, "ga", vim.lsp.buf.code_action, { buffer = ev.buf, desc = "vim.lsp.buf.code_action()" })
        vim.keymap.set("n", "gi", vim.lsp.buf.implementation, { buffer = ev.buf, desc = "vim.lsp.buf.implementation()" })
        vim.keymap.set("n", "gr", vim.lsp.buf.rename, { buffer = ev.buf, desc = "vim.lsp.buf.rename()" })
        vim.keymap.set("n", "gt", vim.lsp.buf.references, { buffer = ev.buf, desc = "vim.lsp.buf.references()" })
        vim.keymap.set("n", "gx", vim.lsp.buf.type_definition, { buffer = ev.buf, desc = "vim.lsp.buf.type_definition()" })
        vim.keymap.set("n", "gl", vim.lsp.codelens.run, { buffer = ev.buf, desc = "vim.lsp.buf.codelens.run()" })
        vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = ev.buf, desc = "vim.lsp.buf.definition()" })
        
        create_auto_format_group(ev, client)
    end
})
