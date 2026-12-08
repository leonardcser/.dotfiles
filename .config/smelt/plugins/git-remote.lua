-- <leader>gu copies the browsable URL of the current repository's remote.
-- <leader>go opens the current branch in the browser: its pull request when
-- `gh` finds one, the branch tree when the branch is pushed, else the
-- repository. Over SSH or mosh, or without a browser, it copies the URL.

local function git(cwd, args)
	return smelt.process.capture("git", args, { cwd = cwd, timeout_secs = 5 })
end

-- Turn a fetch URL into its web URL: scp-style and ssh:// URLs become
-- https, credentials and ports go away, and the `.git` suffix is dropped.
local function web_url(remote)
	local host, path = remote:match("^[%w%-_.]+@([^:/]+):/?(.+)$")
	if not host then
		host, path = remote:match("^%a[%w+.%-]*://([^/]+)/(.+)$")
		if host then
			host = host:gsub("^.*@", ""):gsub(":%d+$", "")
		end
	end
	if not host then
		return nil
	end
	path = path:gsub("/+$", ""):gsub("%.git$", "")
	return "https://" .. host .. "/" .. path
end

-- The branch's upstream remote, else `origin`, else the first remote.
local function pick_remote(cwd, branch)
	if branch then
		local name = git(cwd, { "config", "branch." .. branch .. ".remote" })
		if name and name ~= "." then
			return name
		end
	end
	local remotes = git(cwd, { "remote" })
	if not remotes or remotes == "" then
		return nil
	end
	for name in remotes:gmatch("[^\n]+") do
		if name == "origin" then
			return name
		end
	end
	return remotes:match("[^\n]+")
end

-- Resolve the repository at the session cwd as `{ cwd, branch, remote, url }`.
local function resolve()
	local cwd = smelt.os.cwd()
	if not cwd or not git(cwd, { "rev-parse", "--git-dir" }) then
		return nil, "not in a Git repository"
	end
	local branch = git(cwd, { "branch", "--show-current" })
	if branch == "" then
		branch = nil
	end
	local remote = pick_remote(cwd, branch)
	if not remote then
		return nil, "no Git remote"
	end
	local fetch = git(cwd, { "remote", "get-url", remote })
	local url = fetch and web_url(fetch)
	if not url then
		return nil, "can't make a web URL from remote " .. remote .. ": " .. tostring(fetch)
	end
	return { cwd = cwd, branch = branch, remote = remote, url = url }
end

local function copy(url, reason)
	local ok = pcall(smelt.clipboard.write, url)
	local prefix = reason and (reason .. ": ") or ""
	if ok then
		smelt.notify.info(prefix .. "copied " .. url)
	else
		smelt.notify.error(prefix .. "can't copy " .. url)
	end
end

local function default_branch(repo)
	local head = git(repo.cwd, { "symbolic-ref", "--short", "refs/remotes/" .. repo.remote .. "/HEAD" })
	return head and head:sub(#repo.remote + 2) or nil
end

-- Pull request for the current branch, or the pushed branch tree.
local function branch_url(repo)
	local branch = repo.branch
	if not branch or branch == default_branch(repo) then
		return repo.url
	end
	local merge = git(repo.cwd, { "config", "branch." .. branch .. ".merge" })
	local upstream = merge and merge:gsub("^refs/heads/", "") or branch
	if repo.url:match("^https://github%.com/") then
		local pr = smelt.process.capture("gh", { "pr", "view", "--json", "url", "-q", ".url" }, {
			cwd = repo.cwd,
			timeout_secs = 10,
		})
		if pr and pr ~= "" then
			return pr
		end
	end
	if not git(repo.cwd, { "rev-parse", "--verify", "--quiet", "refs/remotes/" .. repo.remote .. "/" .. upstream }) then
		return repo.url
	end
	local tree = repo.url:match("^https://[^/]*gitlab") and "/-/tree/" or "/tree/"
	return repo.url .. tree .. upstream
end

local function with_repo(fn)
	smelt.spawn(function()
		local repo, err = resolve()
		if not repo then
			smelt.notify.warn(err)
			return
		end
		fn(repo)
	end)
end

smelt.keymap.set("n", "<leader>gu", function()
	with_repo(function(repo)
		copy(repo.url)
	end)
end, { desc = "copy git remote URL" })

smelt.keymap.set("n", "<leader>go", function()
	with_repo(function(repo)
		local url = branch_url(repo)
		local opened = smelt.os.open_url_if_available(url)
		if opened.opened then
			smelt.notify.info("opened " .. url)
		elseif opened.error then
			copy(url, "can't open browser")
		else
			copy(url, opened.reason or "can't open browser")
		end
	end)
end, { desc = "open git remote in browser" })
