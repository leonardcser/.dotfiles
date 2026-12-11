---
description: watch CI, fix failures, push, repeat until green
bash:
  allow:
    [
      "gh run *",
      "git add *",
      "git status *",
      "git log *",
      "git diff *",
      "git commit *",
      "git pull *",
      "git push *",
      "git rev-parse *",
      "git branch *",
    ]
---

## Context

- Branch: !`git branch --show-current`
- Sync with upstream: !`git status --short --branch | head -1`
- Recent runs: !`gh run list --branch "$(git branch --show-current)" --limit 6`

## Your task

Get CI on this branch green and keep it green until it passes.

1. If the latest run of a workflow already failed, fix it now (step 3).
2. Otherwise wait for the runs on the pushed HEAD to finish. Use plain bash,
   run in the background with a long timeout when possible:

   ```bash
   sha=$(git rev-parse HEAD)
   until ids=$(gh run list --commit "$sha" --json databaseId -q '.[].databaseId') && [ -n "$ids" ]; do sleep 10; done
   for id in $ids; do gh run watch "$id" --exit-status --interval 60 >/dev/null; echo "$id $?"; done
   ```

3. For each failed run, read `gh run view <id> --log-failed`, find the root
   cause and fix it. Treat flaky tests as bugs: reproduce them (for example a
   stress run) and make them deterministic. Do not retry or skip them.
4. Run the project's local checks for what you touched, commit with a
   conventional subject, pull with rebase, and push.
5. Go back to step 2 for the new HEAD. Stop when every workflow on HEAD
   passes, then report the commits you pushed in a few lines.
