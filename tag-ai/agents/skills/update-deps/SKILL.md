---
name: update-deps
description: >-
  Update outdated project dependencies safely, one verified commit per
  dependency on a new branch, then open a PR with an old-to-new version table.
  Use when asked to update outdated dependencies, bump deps, or refresh
  packages and open a PR.
disable-model-invocation: true
---

# Update dependencies

Update outdated dependencies to the latest compatible versions without introducing breaking changes, verifying each update in its own commit, then open a PR.

## Defaults

- Scope: patch and minor updates by default. Skip major/breaking upgrades unless the user asks for them, and list skipped majors in the PR body.
- Branch: create a dedicated branch off `origin/main` (or repo default trunk). Use `jj` when `.jj` exists; otherwise Git.
- Commits: one logical commit per dependency (or tightly coupled group, such as `@types/*` or monorepo sibling packages). Plain sentence-case commit messages (e.g. `Update vite from 8.4.0 to 8.4.2`).
- Lockfile and toolchain: use the project's existing package manager (`pnpm`, `bun`, `npm`, `cargo`, `go`, SwiftPM, etc.) and pinned tool versions.

## Workflow

1. Check working copy is clean and up to date with trunk. Create a new branch or bookmark (e.g. `update-dependencies`).
2. Check outdated dependencies using the repo's package manager. Separate safe updates from breaking/major updates.
3. For each dependency (or coupled group):
   - Update the manifest and lockfile.
   - Run the project's build, typecheck, lint, and test commands.
   - If validation fails, investigate: either fix a trivial compatibility tweak or revert that single update and note it as skipped.
   - Commit the update on its own.
4. Push the branch and open a PR (apply repo labels if the repo uses them).
5. Include a Markdown table in the PR body with columns: `Package`, `Old`, `New`, and `Notes` (plus a short list of any skipped major/failing updates).

## Report

Report the PR URL, the version table, any skipped major or failing updates, verification commands run, and final working-copy status.
