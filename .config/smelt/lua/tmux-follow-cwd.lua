-- When this agent moves to another project, agent-mux moves its tmux pane to
-- the workspace of the new project, and the focused clients that show the pane
-- follow it. Resuming a session from another project, or renaming the current
-- one, leaves the pane in place.
-- agent-mux decides where the pane belongs: the session of the project's main
-- checkout, restored when dormant, made when missing.
local tmux_socket = smelt.os.getenv("TMUX")
local pane = smelt.os.getenv("TMUX_PANE")
if not smelt.frontend.is_interactive() or not tmux_socket or tmux_socket == "" or not pane or not pane:match("^%%%d+$") then
	return
end

smelt.events.on("cwd_changed", function(change)
	if change.cause ~= "move" or change.root == change.previous_root then
		return
	end
	smelt.spawn(function()
		local result, err = smelt.process.run("agent-mux", { "move", pane, change.root }, {
			env = { TMUX = tmux_socket },
			timeout_ms = 10000,
		})
		if result and result.exit_code ~= 0 then
			err = result.stderr ~= "" and result.stderr or ("exit " .. result.exit_code)
		end
		if err then
			smelt.log.warn("tmux_follow_cwd_failed", { error = err })
		end
	end)
end)
