-- General keymaps. Git keymaps live in git.lua.

local function map(chord, desc, fn)
	smelt.keymap.set("n", chord, fn, { description = desc })
end

local function command(name, args)
	return function()
		smelt.cmd.run(name, args)
	end
end

map("<leader>r", "resume session", command("resume"))
map("<leader>nh", "clear search highlights", function()
	smelt.vim.clear_search()
end)

-- G moves to the last line of the prompt as usual. Once it has nowhere left to
-- go, G pins the transcript to the bottom instead.
smelt.keymap.set("n", "G", function()
	if smelt.prompt.text():find("\n", smelt.prompt.cursor() + 1, true) then
		return false
	end
	smelt.transcript.follow_tail()
end, { scope = "prompt", description = "go to last line, then pin transcript to bottom" })

map("<leader>ff", "find all files", command("files"))
map("<leader>fg", "find git files", command("files", { "--git" }))
map("<leader>fs", "search all file contents", command("search"))

-- Swap smelt for Neovim's file tree at the session cwd. smelt suspends until
-- Neovim exits, then repaints.
map("<leader>ef", "open file tree in nvim", function()
	local ok, err = smelt.terminal.run({ "nvim", "." }, { cwd = smelt.os.cwd() })
	if not ok then
		smelt.notify.error("nvim failed: " .. tostring(err))
	end
end)

-- Shift+Tab switches project in the overlays that can.
smelt.keymap.set("n", "<S-Tab>", "next_project", { scope = "diff" })
smelt.keymap.set("", "<S-Tab>", "toggle_workspace", { scope = "resume" })
