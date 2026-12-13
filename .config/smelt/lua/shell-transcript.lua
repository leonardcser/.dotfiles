local transcript = smelt.transcript
local bash = transcript.get_tool_presentation("bash")
bash.output_rows = 10
transcript.register_tool("bash", bash)

transcript.groups.register({
	name = "execute",
	selector = { kind = "tool", names = { "bash", "read_process_output" } },
	min = 2,
	default_view = "collapsed",
})

transcript.extend_renderer("execute", function(next, group, ctx)
	local base = next(group, ctx)
	if group.group_kind ~= "execute" or ctx.view_state == "expanded" then
		return base
	end
	local header = smelt.layout.cap(base, { rows = 1, keep = "head" })
	return smelt.layout.vbox({ header, smelt.layout.group_children({ part = "tool_header" }) })
end, { part = "group" })

transcript.extend_renderer("execute", function(next, tool, ctx)
	if ctx.part == "tool_header" and (tool.name == "bash" or tool.name == "read_process_output") then
		local prefix = "  " .. tool.name .. " "
		local summary = tool.summary
		local text = tool.summary_text or ""
		if type(summary) == "table" and summary[1] and summary[1][1] then
			text = summary[1][1].text .. (#summary > 1 and "…" or "")
		end
		local active = tool.name == "bash" and tool.elapsed_active and tool.status ~= "confirm"
		local suffix = ""
		if active then
			local timeout = type(summary) == "table" and summary[1] and summary[1][2]
			suffix = "  " .. smelt.text.format_duration(tool.elapsed_ms or 0)
			if timeout and timeout.title_suffix then suffix = suffix .. " " .. timeout.text end
		end

		local style
		if tool.status == "err" or tool.status == "denied" then
			style = "ErrorMsg"
		elseif tool.status == "pending" or tool.status == "drafting" then
			style = "SmeltToolPending"
		end
		local width = math.max(0, ctx.width - smelt.text.width(prefix .. suffix))
		local row = smelt.layout.line({
			{ text = prefix, style = style or { dim = true } },
			{ text = smelt.text.fit(text, width, { pad = false }), syntax = tool.name == "bash" and "bash" or nil },
			{ text = suffix, style = { dim = true }, selectable = false },
		})
		if not active then return row end

		local hint = bash.compact(tool, ctx)
		if hint then row = smelt.layout.vbox({ row, smelt.layout.gutter(hint, { text = "    " }) }) end
		return smelt.layout.refresh(row, { after_ms = 1000 - (tool.elapsed_ms or 0) % 1000 })
	end
	return next(tool, ctx)
end, { part = "tool_header" })
