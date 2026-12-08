-- Give the session slug a neutral pill, so the theme's accent pill marks
-- managed worktrees only.

if not smelt.frontend.is_interactive() then
	return
end

local session_pill_bg = 245
local slug = smelt.statusline:builtin("slug")

smelt.statusline:add("slug", {
	signals = slug.signals,
	render = function(ctx)
		local item = slug.render(ctx)
		local worktree = smelt.signal.get("cwd_worktree")
		local in_worktree = smelt.signal.get("cwd_managed_worktree") and worktree and worktree ~= ""
		if item and not in_worktree then
			item.style = { hl_group = "SmeltSlug", bg = session_pill_bg }
		end
		return item
	end,
})
