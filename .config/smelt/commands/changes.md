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
base=$(git merge-base HEAD main 2>/dev/null || git merge-base HEAD master 2>/dev/null || git rev-parse HEAD)
echo "Base: $base (compared with the working tree)"
echo; echo "Commits since base:"; git log --oneline "$base..HEAD"
echo; echo "Changed files:"; git diff --stat=120 "$base"
git ls-files --others --exclude-standard | sed 's/^/ new: /'
echo; echo "Projections (id, scope, files it watches):"
if ! command -v projections >/dev/null; then
  echo "(none: the projections CLI is not installed)"
elif ! command -v jq >/dev/null; then
  projections explore --list 2>&1
else
  list=$(projections explore --list --json 2>/dev/null | jq -r '.candidates[] |
    "- \(.id)\(if .requiresTrust then " --trust" else "" end): \(.basis.project // .basis.file // "repo"); \(.definition.relevance | join(" "))"' 2>/dev/null)
  echo "${list:-(none: projections explore found nothing or failed)}"
fi
```

## Your task

Summarize and visualize the changes above for the user. If they named a
different base or range after this prompt, use that instead.

### 1. Gather facts

- Pick the projections that cover a changed file: one whose watched files
  match it, inside its scope. Run each with `projections compare <base> -p
  <id>` (add `--trust` where listed; it runs this repository's own
  extractors).
  Start them all at once, since some take minutes, and read the diff while
  they run. Wait for every one to finish before you answer; don't end your
  turn early. Use the plain text output, not `--json`. If more than five
  apply, run the five with the most changed files.
- Read the diff (`git diff <base>`) for what the projections don't show:
  intent, behavior changes and the details of anything marked modified.
- If no projection applies or the CLI is missing, skip the projections and
  work from the diff alone: draw the diagrams from the code structure you
  read, with the same colors. Don't install the CLI or suggest it.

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
