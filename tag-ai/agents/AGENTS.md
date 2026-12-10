## Working style

- Requests for suggestions, reviews, or plans do not authorize implementation.
- Keep changes focused on the requested work. Avoid unrelated cleanup.
- Make routine implementation decisions without asking for confirmation.

## Shell

- Use fish syntax for commands intended for me to run.
- Prefer the project's existing build commands and pinned tool versions.

## Testing

- Prefer tests of meaningful behavior over tests that mirror implementation.
- Avoid trivial tests and duplicate coverage.
- For visual, layout, loading-state, or TUI rendering changes, verify the rendered output directly (e.g., browser at desktop and mobile viewports including initial reload, or captured terminal output) before handing back, unless I reserved manual testing.
- If I reserve manual testing, do not launch the app. Build, run automated
  checks, and provide a short manual test path.
- Report what was verified and what still needs manual testing.

## Delivery

- Keep commits focused and independently reviewable.
- Prefer linear history: logical commits per concern, rebase onto `main` (no merge commits), and rebase-merge PRs.
- Before opening a PR or landing non-trivial changes, run the `ship-check` skill (full checks, risk-based live verification, and verification receipt; only run cross-model review if asked).
- When asked to "ship" or "land" a change, run `ship-check`, commit logically, push, open a PR (with repo labels if used), and rebase-merge once CI passes unless told to stop before merging.
- After pushing, verify the remote refs and report the working-copy status.

## Communication

- Use plain, concise language and concrete claims.
- Explain what changed, why, and how it was verified.
- Support performance claims with measurements.

## Source control

- Use `jj` if `.jj` directory exists.
- Use plain sentence-case for both commit messages and PR titles; avoid conventional commit prefixes (`feat:`, `fix:`, `chore:`) unless the project already uses that style.
