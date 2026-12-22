---
name: update-deps
description: >-
  Update outdated project dependencies safely, one verified commit per
  dependency on a new branch, open a PR with an old-to-new version table, and
  rebase-merge once CI passes unless told to stop. Use when asked to update
  outdated dependencies, bump deps, or refresh packages.
disable-model-invocation: true
---

# Update dependencies

Update outdated dependencies to the latest compatible versions without introducing breaking changes, verifying each update in its own commit, opening a PR, and rebase-merging once CI passes unless told to stop before merging.

## Defaults

- Scope: patch and minor updates by default. Skip major/breaking upgrades unless the user asks for them, and list skipped majors in the PR body.
- Branch: create a dedicated branch off `origin/main` (or repo default trunk). Use `jj` when `.jj` exists; otherwise Git.
- Commits: one logical commit per dependency (or tightly coupled group, such as `@types/*` or monorepo sibling packages). Plain sentence-case commit messages (e.g. `Update vite from 8.4.0 to 8.4.2`).
- Lockfile and toolchain: use the project's existing package manager (`pnpm`, `bun`, `npm`, `cargo`, `go`, SwiftPM, etc.) and pinned tool versions. When bumping `pnpm` (`packageManager`), also sync `mise.toml` if present, ensure `packageManagerDependencies` in `pnpm-lock.yaml` is refreshed, verify with `CI=true pnpm install --frozen-lockfile`, and prune obsolete `minimumReleaseAgeExclude` entries in `pnpm-workspace.yaml`.

## Workflow

1. Check working copy is clean and up to date with trunk. Create a new branch or bookmark (e.g. `update-dependencies`).
2. Check outdated dependencies using the repo's package manager. Separate safe updates from breaking/major updates.
3. For each dependency (or coupled group):
   - Update the manifest and lockfile.
   - Run the typecheck and tests relevant to the update. For risky packages (frameworks, compilers, bundlers), run the full build, typecheck, lint, and test suite.
   - If validation fails, investigate: either fix a trivial compatibility tweak or revert that single update and note it as skipped.
   - Commit the update on its own.
4. Run the full build, typecheck, lint, and test suite once on the final commit. If it fails, find the responsible update, then fix or revert it and re-run the suite.
5. Push the branch and open a PR (apply repo labels if the repo uses them).
6. Include a Markdown table in the PR body with columns: `Package`, `Old`, `New`, and `Notes` (plus a short list of any skipped major/failing updates).
7. Watch CI and rebase-merge the PR once checks pass, unless the user asked to stop for review or CI fails.

## Report

Report the PR URL and merge status, the version table, any skipped major or failing updates, verification commands run, and final working-copy status.
