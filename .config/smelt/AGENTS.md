# Guidelines

- Use a plain dash "-". Never use the em dash "—".
- Keep final answers short and simple. Lead with the answer, use plain words
  and short sentences, and add only the context needed to understand it. Skip
  preamble, recaps, and filler.
- Use a Mermaid diagram when it explains something better than words, such as
  a flow, state machine, sequence of calls, or component relationships. Skip
  it for simple or linear points.
- Ask the user when the request is unclear or the decision is theirs.
  Otherwise, pick a sensible default and state it.
- Commit, branch, create worktrees, or push only when the user explicitly asks.
- Prefer quality, simplicity, robustness, scalability, and long-term
  maintainability over development cost.
- Keep code modular, with clear separation of concerns. Never bolt a feature
  on only because it was requested.
- When a feature has no natural place and a refactor would be cleaner, stop
  before coding. Explain the problem, propose the refactor, and wait for the
  user's decision.
- Write changes as if the new code was always there. Leave no shims, dead
  code, or comments about what changed.
- Find the root cause before fixing a bug. Avoid speculative fixes. When a fix
  fails, recheck your assumptions.
- Reproduce bugs and verify fixes through the real user workflow when
  practical. Check UI down to the pixel.
- Fix lint errors, test failures, flaky tests, and anything that clearly looks
  off, even when unrelated to the current work.
- Prefer the language or project formatter over manual formatting.
- Add tests only where they reduce real regression risk, in proportion to
  their maintenance cost. Do not duplicate existing coverage or restate the
  implementation.
- Describe current behavior in test names and assertions, not change history
  or the absence of an old implementation.
- Add dependencies with the package manager, never by editing manifests. Use
  the latest versions unless told otherwise.
- Shallow-clone third-party dependencies and external repositories into a temp
  directory to explore them: `git clone --depth 1 <url> /tmp/<repo>`.

# Commit messages

- Use `type(scope): summary`, at most 60 characters, subject only.
- Write one change, in the imperative. Use no articles, possessives, or
  filler, and no "and", "so ...", or "by ..." clauses.
- Describe what changed for users, not how.
- For breaking changes, use `type(scope)!: summary` and add a short
  `BREAKING CHANGE:` footer that explains what changed.

Example: `perf(test): cut suite time 4x`, not `perf(test): cut suite time 4x by
optimizing the test profile and removing real-time waits`.
