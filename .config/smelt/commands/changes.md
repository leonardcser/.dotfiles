---
description: summarize and visualize what changed on this branch
agent_skill: true
bash:
  allow:
    [
      "git diff *",
      "git log *",
      "git status *",
      "git merge-base *",
      "git show *",
      "projections compare *",
      "projections explore *",
    ]
---

## Context

```!
python3 - <<'EOF'
import json, pathlib, shutil, subprocess

def git(*args):
    r = subprocess.run(["git", *args], capture_output=True, text=True)
    return r.stdout.rstrip() if r.returncode == 0 else ""

trunk = next((b for b in ("main", "master", "origin/HEAD") if git("rev-parse", "--verify", "-q", b)), "HEAD")
base = git("merge-base", trunk, "HEAD") or "HEAD"
changed = sorted(set(git("diff", "--name-only", base).splitlines()
                     + git("ls-files", "--others", "--exclude-standard").splitlines()))

print(f"Base: {base[:12]} (merge-base of {trunk} and HEAD); compared with the working tree.")
print(f"Branch: {git('branch', '--show-current') or 'detached'}")
print("\nCommits since base:")
print(git("log", "--oneline", f"{base}..HEAD") or "(none)")
print("\nDiff stat (tracked):")
print(git("diff", "--stat=120", base) or "(none)")
untracked = git("ls-files", "--others", "--exclude-standard")
if untracked:
    print("\nUntracked files:\n" + untracked)

print("\nProjections that cover changed files:")
if not shutil.which("projections"):
    print("(projections CLI not on PATH)")
else:
    r = subprocess.run(["projections", "explore", "--list", "--json"], capture_output=True, text=True)
    try:
        candidates = json.loads(r.stdout)["candidates"]
    except Exception:
        candidates = []
        print("(projections explore failed: " + r.stderr.strip()[:300] + ")")
    found = False
    for c in candidates:
        globs = c.get("definition", {}).get("relevance") or []
        project = (c.get("basis") or {}).get("project")
        hits = [f for f in changed
                if any(pathlib.PurePath(f).full_match(g) for g in globs)
                and (not project or project == "." or f.startswith(project.rstrip("/") + "/"))]
        if hits:
            found = True
            trust = " --trust" if c.get("requiresTrust") else ""
            mins = round(c.get("timeoutMs", 0) / 60000, 1)
            print(f"- {c['id']}{trust}: {c['title']}; {len(hits)} changed files; up to {mins} min")
    if not found:
        print("(none)")
EOF
```

## Your task

Summarize and visualize the changes above for the user. If they named a
different base or range after this prompt, use that instead.

### 1. Gather facts

- Run every listed projection with `projections compare <base> -p <id>`
  (add `--trust` where listed; it runs this repository's own extractors).
  Start them all at once, since some take minutes, and read the diff while
  they run. Wait for every one to finish before you answer; don't end your
  turn early. Use the plain text output, not `--json`. If more than five
  apply, run the five with the most changed files.
- Read the diff (`git diff <base>`) for what the projections don't show:
  intent, behavior changes and the details of anything marked modified.
- If no projection applies or the CLI is missing, work from the diff alone.

Projections are the source of truth for structure (what was added, removed
or modified). Don't invent entities or edges they don't show; the diff fills
in the why.

### 2. Answer

Keep it short and visual. No preamble.

1. **One-paragraph summary**: what this change does and why it matters, in
   plain words.
2. **Diagrams**: one colored Mermaid flowchart per area that changed in
   structure (a crate's API, dependencies, CI jobs, a module's flow). Skip
   areas whose change is trivial. Each diagram:
   - shows the changed items plus only the neighbors needed to read them;
     at most about 12 nodes, so it fits a terminal;
   - uses `flowchart LR`, or `TB` when it is deep rather than wide;
   - groups children in `subgraph` boxes by their parent (module, type,
     crate), labeled with the parent's name;
   - uses short labels (`render`, not the full path); add `()` for functions;
   - colors status with exactly these classes, and leaves context nodes
     unstyled:

     ```
     classDef added fill:#1a7f37,stroke:#3fb950,color:#ffffff
     classDef removed fill:#a40e26,stroke:#f85149,color:#ffffff
     classDef modified fill:#9a6700,stroke:#d29922,color:#ffffff
     ```

     Assign with `A:::added` or `class A,B removed`. Draw edges to removed
     items dotted (`-.->`). Color new or removed edges with
     `linkStyle <n> stroke:#3fb950` or `stroke:#f85149`, where `n` is the
     0-based order of the edge in the source; count carefully.
   - is followed by one line saying what to notice in it.
3. **Notable**: up to five bullets on what a reviewer should look at:
   breaking API changes, new dependencies, removed behavior, risky spots.
   Skip the section if nothing stands out.

Don't paste projection output or list every change; the diagrams carry it.
