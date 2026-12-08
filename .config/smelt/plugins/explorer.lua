-- <leader>ef swaps smelt for Neovim's file tree at the session cwd. smelt
-- suspends until Neovim exits, then repaints.

smelt.keymap.set("n", "<leader>ef", function()
	local ok, err = smelt.terminal.run({ "nvim", "." }, { cwd = smelt.os.cwd() })
	if not ok then
		smelt.notify.error("nvim failed: " .. tostring(err))
	end
end, { desc = "open file tree in nvim" })
