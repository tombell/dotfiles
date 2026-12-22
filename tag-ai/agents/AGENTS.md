## Working style

- Requests for suggestions, reviews, or plans do not authorize implementation.
- Keep changes focused on the requested work. Avoid unrelated cleanup.
- Make routine implementation decisions without asking for confirmation.
- Once I approve a multi-phase plan, execute all approved phases end-to-end (stacking layers with `gh-stack` when requested) instead of pausing after Phase 1 to ask permission for Phase 2; stop only if an assumption breaks or a material decision is missing.

## Shell

- Use fish syntax for commands intended for me to run.
- Prefer the project's existing build commands and pinned tool versions.

## Testing

- Prefer tests of meaningful behavior over tests that mirror implementation.
- Avoid trivial tests and duplicate coverage.
- Run tests for what changed once, then the full suite once at the end. Don't re-run passing checks unless the code changed.
- Don't benchmark unless I ask or you're making a performance claim.
- For visual, layout, loading-state, or TUI rendering changes, verify the rendered output directly (e.g., browser at desktop and mobile viewports including initial reload, or captured terminal output) before handing back, unless I reserved manual testing.
- If I reserve manual testing, do not launch the app. Build, run automated
  checks, and provide a short manual test path.
- Report what was verified and what still needs manual testing.

## Delivery

- Keep commits focused and independently reviewable.
- Prefer linear history: logical commits per concern, rebase onto `main` (no merge commits), and rebase-merge PRs.
- Before opening a PR or landing non-trivial changes, run the `ship-check` skill (full checks, risk-based live verification, and verification receipt; only run cross-model review if asked).
- When asked to "ship" or "land" a change, run `ship-check`, commit logically, and follow the repo's convention: on repos that use PRs/CI, push a branch, open a PR (with repo labels if used), and rebase-merge once CI passes unless told to stop before merging; on solo, brand, dotfiles, or README-only repos without a PR workflow, commit and push directly to `main` (cleaning up any temporary worktree/branch if created) unless told to open a PR.
- After pushing, verify the remote refs and report the working-copy status.

## Communication

- Use plain, concise language and concrete claims.
- Explain what changed, why, and how it was verified.
- Support performance claims with measurements.

## Source control

- Use `jj` if `.jj` directory exists, and always pass `--no-pager` so commands like `jj log` or `jj diff` never block on a pager.
- Use plain sentence-case for both commit messages and PR titles; avoid conventional commit prefixes (`feat:`, `fix:`, `chore:`) unless the project already uses that style.
