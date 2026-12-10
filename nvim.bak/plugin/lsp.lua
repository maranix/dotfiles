local version = vim.version

local lsp_list = {
	lua_ls = {},
	dartls = {},
	tsc = {},
	sourcekit = {},
	basedpyright = {
		settings = {
			basedpyright = {
				-- Let Ruff handle import sorting
				disableOrganizeImports = true,
			},
			python = {
				analysis = {
					ignore = { "*" },
				},
			},
		},
	},
	ruff = {},
}

vim.pack.add({
	-- Mason --
	{
		src = "https://github.com/mason-org/mason.nvim",
		name = "mason",
		version = version.range("2.x"),
	},
	{
		src = "https://github.com/mason-org/mason-lspconfig.nvim",
		name = "mason-lspconfig",
		version = version.range("2.x"),
	},
	-- Mason --

	--- Lsp Config --
	{
		src = "https://github.com/neovim/nvim-lspconfig",
		name = "lspconfig",
		version = version.range("2.x"),
	},
	{
		src = "https://github.com/folke/lazydev.nvim",
		name = "lazydev",
		version = version.range("1.x"),
	},
	--- Lsp Config --

	-- Blink (completion, snippets etc) --
	{
		src = "https://github.com/saghen/blink.cmp",
		name = "blink",
		version = version.range("1.x"),
	},
	{ src = "https://github.com/rafamadriz/friendly-snippets", name = "friendly-snippets" },
	-- Blink --

	-- Formatter --
	{
		src = "https://github.com/stevearc/conform.nvim",
		name = "conform",
		version = version.range("9.x"),
	},
	-- Formatter --

	-- Diagnostic --
	{
		src = "https://github.com/folke/trouble.nvim",
		name = "trouble",
		version = "main",
	},
	-- Diagnostic --

	-- Fidget --
	{ src = "https://github.com/j-hui/fidget.nvim", name = "fidget", version = version.range("1.x") },
	-- Fidget --
})

-- Lazy Load plugins
vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile" }, {
	once = true,
	callback = function()
		require("mason").setup()

		-- Schedule Mason to run without blocking the UI
		vim.schedule(function()
			local langs = vim.tbl_filter(function(name)
				if name == "dartls" or name == "sourcekit" then
					return false
				end

				return true
			end, vim.tbl_keys(lsp_list))

			require("mason-lspconfig").setup({
				ensure_installed = langs,
			})
		end)

		-- Fidget
		require("fidget").setup({})

		-- Trouble
		require("trouble").setup({})
		vim.keymap.set("n", "<leader>xx", function()
			require("trouble").toggle("diagnostics")
		end, { desc = "Diagnostics (Trouble)" })

		-- Blink.cmp & nvim-lspconfig
		local blink = require("blink.cmp")
		blink.setup({
			keymap = { preset = "enter" },
			signature = { enabled = true },
			completion = { list = { selection = { preselect = true, auto_insert = true } } },
			sources = {
				default = { "lazydev", "lsp", "snippets", "buffer", "path" },
				providers = {
					lazydev = {
						name = "LazyDev",
						module = "lazydev.integrations.blink",
						-- make lazydev completions top priority (see `:h blink.cmp`)
						score_offset = 100,
					},
					snippets = {
						opts = {
							extended_filetypes = {
								javascript = { "jsdoc" },
								dart = { "flutter" },
							},
						},
					},
				},
			},
		})

		local on_attach = function(client, bufnr)
			if client.name == "ruff" then
				client.server_capabilities.hoverProvider = false
			end

			local opts = { noremap = true, silent = true, buf = bufnr }

			vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
			vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
			vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
			vim.keymap.set("n", "gD", vim.lsp.buf.declaration, opts)
			vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
			vim.keymap.set("n", "gi", vim.lsp.buf.implementation, opts)
			vim.keymap.set("n", "gy", vim.lsp.buf.type_definition, opts)
			vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)
			vim.keymap.set("i", "<C-k>", vim.lsp.buf.signature_help, opts)

			-- Diagnostic
			vim.keymap.set("n", "[d", function()
				vim.diagnostic.jump({ count = -1 })
			end, opts)
			vim.keymap.set("n", "]d", function()
				vim.diagnostic.jump({ count = 1 })
			end, opts)
		end

		local sourcekit_exec_path =
			"/Applications/Xcode.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/sourcekit-lsp"
		local sourcekit_bin = vim.fn.executable(sourcekit_exec_path) == 1 and sourcekit_exec_path or "sourcekit-lsp"

		for server, config in pairs(lsp_list) do
			config.capabilities = blink.get_lsp_capabilities(config.capabilities)
			config.on_attach = on_attach

			if server == "sourcekit" then
				config.cmd = { sourcekit_bin }
			end

			vim.lsp.config(server, config)
			vim.lsp.enable(server)
		end
	end,
})

vim.api.nvim_create_autocmd("BufWritePre", {
	once = true,
	callback = function(args)
		local status, conform = pcall(require, "conform")
		if status then
			conform.setup({
				formatters = {
					swift_format = {
						stdin = false,
						args = { "$FILENAME", "--in-place" },
					},
				},
				formatters_by_ft = {
					lua = { "stylua" },
					swift = { "swift_format" },
					python = {
						-- To fix auto-fixable lint errors.
						"ruff_fix",
						-- To run the Ruff formatter.
						"ruff_format",
						-- To organize the imports.
						"ruff_organize_imports",
					},
				},
				format_on_save = {
					timeout_ms = 500,
					lsp_format = "fallback",
				},
			})

			conform.format({ bufnr = args.buf, lsp_format = "fallback" })
		end
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	once = true,
	pattern = "lua",
	callback = function()
		local status, lazydev = pcall(require, "lazydev")
		if status then
			lazydev.setup({
				library = {
					{ path = "${3rd}/luv/library", words = { "vim%.uv" } },
				},
			})
		end
	end,
})
