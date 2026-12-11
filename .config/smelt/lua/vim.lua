-- Return the prompt to normal mode after each sent message.
smelt.events.on("input_submit", function()
	local mode = smelt.vim.mode()
	if mode and mode ~= "normal" then
		smelt.vim.set_mode("normal")
	end
end)
