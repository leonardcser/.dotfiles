-- Core settings. Providers, permissions, keymaps, git and the statusline live
-- in lua/, required at the end of this file.

smelt.settings.vim = true
smelt.settings.show_prediction = false
smelt.settings.file_icons = true
smelt.settings.autoupgrade_channel = "unstable"
smelt.settings.compact_ahead = true
smelt.settings.wheel.max_lines = 5

-- Start mode and reasoning from these defaults, not the last-used picks.
smelt.settings.defaults = {
	mode = "write",
	reasoning_effort = "medium",
}
smelt.settings.remember = {
	mode = false,
	reasoning_effort = false,
}

-- Hide the startup shortcuts without changing prompt tips.
if smelt.frontend.is_interactive() then
	smelt.banner.source("tips", function() return nil end)
end

-- Set before lua/ modules register <leader> keymaps.
smelt.keymap.set_leader("<space>")

-- Opt-in plugins
require("smelt.plugins.which_key")
require("smelt.plugins.goal")
if smelt.ipc then require("smelt.plugins.peers") end
require("smelt.plugins.show_ansi")
if smelt.frontend.is_interactive() then require("smelt.plugins.image_viewer") end
require("smelt.plugins.plot")
require("smelt.plugins.workspace")
if smelt.frontend.is_interactive() and smelt.history.complete then
	require("smelt.plugins.autocomplete")
end
--[[
if smelt.frontend.is_interactive() and smelt.rpc then
	require("cursortab").setup({
		contribute_data = false,
		matching_prompts = 3,
		predict_next_prompt = true,
		provider = {
			type = "sweep",
			model = "sweep-next-edit-7B",
			max_prompt_bytes = 1776,
			max_tokens = 256,
			url = "https://llm.home.devleo.ch",
			api_key_env = "BOX_API_KEY",
		},
	})
end
]]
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
require("statusline")
require("tmux-follow-cwd")
