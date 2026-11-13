vim.pack.add({
	{ src = "https://github.com/wojciech-kulik/xcodebuild.nvim", name = "xcodebuild", version = "main" },
	{ src = "https://github.com/MunifTanjim/nui.nvim", name = "nui", version = "0.4.0" },
	{ src = "https://github.com/ibhagwan/fzf-lua", name = "fzf-lua", version = "main" },
})

local setup_done = false
local function load_xcodebuild()
	if setup_done then
		return
	end
	setup_done = true

	require("xcodebuild").setup({
		logs = {
			logs_formatter = nil,
		},
	})
end

-- 1. Lazy load on keymap press
vim.keymap.set("n", "<leader>X", function()
	load_xcodebuild()
	vim.cmd("XcodebuildPicker")
end, { desc = "Show Xcodebuild Actions" })

-- 2. Lazy load when opening Swift/Obj-C files
vim.api.nvim_create_autocmd("FileType", {
	pattern = { "swift", "objc", "objcpp" },
	once = true,
	callback = load_xcodebuild,
})

-- 3. Intercept :Xcodebuild... user commands if typed manually
vim.api.nvim_create_autocmd("CmdlineEnter", {
	once = true,
	callback = function()
		-- Load in the background as soon as cmdline is used
		load_xcodebuild()
	end,
})
