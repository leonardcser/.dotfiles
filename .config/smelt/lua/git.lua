-- Git keymaps for the repository at the session cwd.
--
-- Status and log open the /diff viewer. Interactive rebase runs on the
-- terminal so Git's editor works. Other commands run in the background and
-- report the result. <leader>go opens the branch's pull request when `gh`
-- finds one, the branch tree when the branch is pushed, else the repository.
-- Without a browser (over SSH or mosh, say), it copies the URL.

-- Git must never wait on a terminal prompt it does not own.
local GIT_ENV = { GIT_TERMINAL_PROMPT = "0" }

-- Run `cmd args` and return its trimmed stdout, or nil when it fails.
local function output(cmd, args, opts)
	local result = smelt.process.run(cmd, args, opts)
	if not result or result.exit_code ~= 0 then
		return nil
	end
	return (result.stdout:gsub("%s+$", ""))
end

-- Run `git <args>` and return its trimmed stdout, or nil when it fails.
local function capture(cwd, args)
	return output("git", args, { cwd = cwd, env = GIT_ENV, timeout_ms = 5000 })
end

local function map(chord, desc, fn)
	smelt.keymap.set("n", chord, fn, { description = desc })
end

local function last_line(text)
	return text:gsub("%s+$", ""):match("[^\n]*$")
end

-- Run `git <args>` in the background and report the result.
local function background(label, args)
	return function()
		smelt.spawn(function()
			smelt.notify.info(label .. "...")
			local result, err = smelt.process.run("git", args, {
				cwd = smelt.os.cwd(),
				env = GIT_ENV,
				timeout_ms = 120000,
			})
			if not result then
				smelt.notify.error(label .. " failed: " .. tostring(err))
			elseif result.exit_code ~= 0 then
				smelt.notify.error(label .. " failed: " .. last_line(result.stderr ~= "" and result.stderr or result.stdout))
			else
				smelt.notify.info(label .. " done")
			end
		end)
	end
end

-- Remote URLs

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
		local name = capture(cwd, { "config", "branch." .. branch .. ".remote" })
		if name and name ~= "." then
			return name
		end
	end
	local remotes = capture(cwd, { "remote" })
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
	if not capture(cwd, { "rev-parse", "--git-dir" }) then
		return nil, "not in a Git repository"
	end
	local branch = capture(cwd, { "branch", "--show-current" })
	if branch == "" then
		branch = nil
	end
	local remote = pick_remote(cwd, branch)
	if not remote then
		return nil, "no Git remote"
	end
	local fetch = capture(cwd, { "remote", "get-url", remote })
	local url = fetch and web_url(fetch)
	if not url then
		return nil, "can't make a web URL from remote " .. remote .. ": " .. tostring(fetch)
	end
	return { cwd = cwd, branch = branch, remote = remote, url = url }
end

local function default_branch(repo)
	local head = capture(repo.cwd, { "symbolic-ref", "--short", "refs/remotes/" .. repo.remote .. "/HEAD" })
	return head and head:sub(#repo.remote + 2) or nil
end

-- Pull request for the current branch, or the pushed branch tree.
local function branch_url(repo)
	local branch = repo.branch
	if not branch or branch == default_branch(repo) then
		return repo.url
	end
	local merge = capture(repo.cwd, { "config", "branch." .. branch .. ".merge" })
	local upstream = merge and merge:gsub("^refs/heads/", "") or branch
	if repo.url:match("^https://github%.com/") then
		local pr = output("gh", { "pr", "view", "--json", "url", "-q", ".url" }, {
			cwd = repo.cwd,
			timeout_ms = 10000,
		})
		if pr and pr ~= "" then
			return pr
		end
	end
	if not capture(repo.cwd, { "rev-parse", "--verify", "--quiet", "refs/remotes/" .. repo.remote .. "/" .. upstream }) then
		return repo.url
	end
	local tree = repo.url:match("^https://[^/]*gitlab") and "/-/tree/" or "/tree/"
	return repo.url .. tree .. upstream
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

local function with_repo(fn)
	return function()
		smelt.spawn(function()
			local repo, err = resolve()
			if not repo then
				smelt.notify.warn(err)
				return
			end
			fn(repo)
		end)
	end
end

-- Keymaps

map("<leader>gs", "open git status", function()
	smelt.cmd.run("diff")
end)
map("<leader>gl", "show git log", function()
	smelt.cmd.run("diff", { "--history" })
end)

map("<leader>gi", "initialize git repository", background("git init", { "init" }))
map("<leader>ga", "stage tracked changes", background("git add -u", { "add", "-u" }))
map("<leader>gp", "push to origin", background("git push", { "push", "origin" }))
map("<leader>gP", "pull with rebase", background("git pull", { "pull", "--rebase", "--prune" }))
map("<leader>gf", "push with lease", background("git push --force-with-lease", { "push", "--force-with-lease" }))

-- Rebase the last 6 commits, or from the root when the branch has fewer.
map("<leader>gr", "interactive rebase", function()
	smelt.spawn(function()
		local cwd = smelt.os.cwd()
		local count = tonumber(capture(cwd, { "rev-list", "--count", "HEAD" }))
		if not count then
			smelt.notify.warn("no commits to rebase")
			return
		end
		local ok, err = smelt.terminal.run({ "git", "rebase", "-i", count <= 6 and "--root" or "HEAD~6" }, { cwd = cwd })
		if not ok then
			smelt.notify.error("git rebase failed: " .. tostring(err))
		end
	end)
end)

map("<leader>gu", "copy git remote URL", with_repo(function(repo)
	copy(repo.url)
end))

map("<leader>go", "open git remote in browser", with_repo(function(repo)
	local url = branch_url(repo)
	local opened = smelt.os.open_url(url)
	if opened.opened then
		smelt.notify.info("opened " .. url)
	else
		copy(url, opened.error and "can't open browser" or (opened.reason or "can't open browser"))
	end
end))
