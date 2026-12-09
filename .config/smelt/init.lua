-- Core settings. Providers, permissions, keymaps, git and the statusline live
-- in plugins/, which smelt runs after this file.

smelt.settings.vim = true
smelt.settings.show_prediction = false
smelt.settings.file_icons = true
smelt.settings.autoupgrade_channel = "unstable"

-- Start mode and reasoning from these defaults, not the last-used picks.
smelt.settings.defaults = {
	mode = "write",
	reasoning_effort = "medium",
}
smelt.settings.remember = {
	mode = false,
	reasoning_effort = false,
}

-- Set before plugins/ registers <leader> keymaps.
smelt.keymap.set_leader("<space>")

-- Opt-in plugins
require("smelt.plugins.which_key")
require("smelt.plugins.goal")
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
