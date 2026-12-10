vim.pack.add({
	{ src = "https://github.com/mfussenegger/nvim-lint", name = "nvim-lint", version = "master" },
})

local lint = require("lint")
lint.linters_by_ft = {
	swift = { "swiftlint" },
	python = { "ruff" },
}

local lint_augroup = vim.api.nvim_create_augroup("lint", { clear = true })

vim.api.nvim_create_autocmd({ "BufWritePost", "BufReadPost", "InsertLeave", "TextChanged" }, {
	group = lint_augroup,
	callback = function()
		if vim.endswith(vim.fn.bufname(), "swiftinterface") then
			return
		end

		local names = vim.tbl_filter(function(name)
			local linter = lint.linters[name]
			local cmd = linter and (type(linter.cmd) == "function" and linter.cmd() or linter.cmd) or name
			return vim.fn.executable(cmd) == 1
		end, lint.linters_by_ft[vim.bo.filetype] or {})

		if #names > 0 then
			lint.try_lint(names)
		end
	end,
})
