---
name: rebase-onto-main
description: >-
  Fetch origin trunk and rebase the current branch onto it with no merge commit,
  resolve conflicts, verify checks, and force-with-lease push PR branches by
  default. Use when a PR has merge conflicts and rebase merging is preferred;
  when asked to fetch origin/main and rebase merge main into this branch; or
  when named rebase-onto-main / rebase onto main.
---

# Rebase onto main

Update the current branch by rebasing onto the remote trunk. Never create a merge commit.

## Defaults

- Trunk: `main` on `origin` (`origin/main`). Use another trunk only if the user or repo default says so.
- Method: rebase only. Never `git merge`, never `--no-ff`, never a merge commit.
- Push: on a feature branch tracking a remote PR (never `main`), run the repo's checks after a clean rebase and push with `--force-with-lease` (Git) or the jj equivalent by default, unless the user says not to push or a conflict requires user input. Never bare `--force`.
- Landing: if asked to `"rebase and land"` / `"rebase and merge"`, also watch CI and rebase-merge the PR once checks pass.
- Stacked PRs / `gh stack` checkout: stop and use the `gh-stack` skill instead of rebasing a single branch in place.

## Preconditions

1. Confirm a clean worktree aside from the intentional rebase. If unrelated dirty files would be risked, stop and report them.
2. Record branch name, upstream, and HEAD (full SHA or jj change id) before changing history.
3. Detect VCS: use `jj` when `.jj` exists; otherwise Git.

## Git workflow

```sh
git fetch origin
git rebase origin/main
```

If the branch is a feature branch tracking a remote (and not told to skip pushing), run the repo's check command after a clean rebase, then push:

```sh
git push --force-with-lease
```

## jj workflow

```sh
jj git fetch
jj rebase -d main@origin
```

If bookmarks need moving onto the rebased tip, do that explicitly. On a feature bookmark tracking a remote (and not told to skip pushing), run checks and push (`jj git push` with the repo's usual bookmark flags). Never invent a merge-style commit.

## Conflicts

1. Resolve one commit at a time. Prefer keeping this branch's intent when both sides changed the same code for different reasons; prefer trunk when this branch only lagged an upstream rename, move, or mechanical update.
2. After each resolution: `git add` the paths, then `git rebase --continue` (or the jj continue/resolve path in use).
3. Do not skip commits to "make it green" unless the user says to.
4. If a conflict is ambiguous product-wise, stop, show the conflicting hunks and both sides' intent, and ask. Do not guess on license headers, public API shape, or migration ordering.
5. On hard failure or user abort: `git rebase --abort` (or jj undo/restore to the recorded pre-rebase state). Leave the branch as it was.

## Report

Always report:

- Trunk ref used and whether fetch moved it
- Before and after tip SHAs / change ids
- Conflict paths and how each was resolved (one line each)
- Whether the branch needs a force-with-lease push, and whether that push ran
- Final `git status` / `jj status`
