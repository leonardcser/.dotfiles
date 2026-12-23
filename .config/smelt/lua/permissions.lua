-- Permission policy. The workspace and temp dirs are "allow" by default.

local readonly = smelt.permissions.paths()["~/.ssh/config"] == "read"
smelt.permissions.paths({
	["~/.cargo"] = "allow",
	["~/.config/gh"] = readonly and "read" or "allow",
	["~/.ssh/id_ed25519.pub"] = readonly and "read" or nil,
})

-- Tools that run without asking in every mode.
local always_allow = {
	web_search = true,
	web_fetch = true,
	nvim_lsp_read_lints = true,
	-- Claude Code's Agent is "full". Its subagent's tool calls still go
	-- through this policy.
	Agent = true,
	-- Claude Code's SendMessage is "full" because it can also reach other
	-- sessions. Allow it like Agent.
	SendMessage = true,
	-- Only analyzes the Svelte code it is given.
	["mcp__svelte__svelte-autofixer"] = true,
}

-- Claude Code's own Bash runs outside smelt's sandbox, so smelt counts it as
-- "full". In write mode, run it without asking anyway.
local function claude_code_bash_in_write(call)
	if call.tool ~= "bash" or call.mode.name ~= "write" then
		return false
	end
	local model = smelt.signal.get("model")
	return model ~= nil and model:find("^claude%-code/") ~= nil
end

smelt.extend("permissions.check", "personal.policy", function(next, call)
	if always_allow[call.tool] or claude_code_bash_in_write(call) then
		return "allow"
	end
	return next(call)
end)
