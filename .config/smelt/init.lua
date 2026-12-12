-- Core settings. Providers, permissions, keymaps, git and the statusline live
-- in lua/, required at the end of this file.

smelt.settings.vim = true
smelt.settings.show_prediction = false
smelt.settings.file_icons = true
smelt.settings.autoupgrade_channel = "unstable"
-- Enable adaptive timing on builds that support it.
for key in pairs(smelt.settings) do
	if key == "speculative_compaction" then
		smelt.settings.speculative_compaction = true
		break
	end
end

-- Start mode and reasoning from these defaults, not the last-used picks.
smelt.settings.defaults = {
	mode = "write",
	reasoning_effort = "medium",
}
smelt.settings.remember = {
	mode = false,
	reasoning_effort = false,
}

-- Set before lua/ modules register <leader> keymaps.
smelt.keymap.set_leader("<space>")

-- Opt-in plugins
require("smelt.plugins.which_key")
require("smelt.plugins.goal")
if smelt.ipc then require("smelt.plugins.peers") end
require("smelt.plugins.show_ansi")
require("smelt.plugins.plot")
require("smelt.plugins.lsp").setup({
	start = "background",
	servers = {
		["rust-analyzer"] = {
			cmd = { "rust-analyzer" },
			extensions = { "rs" },
			language_id = "rust",
			root_markers = { "Cargo.toml", "rust-project.json", ".git" },
		},
	},
})

-- Personal config in lua/
require("git")
require("keymaps")
require("permissions")
require("providers")
require("shell-transcript")
require("statusline")
require("tmux-follow-cwd")
