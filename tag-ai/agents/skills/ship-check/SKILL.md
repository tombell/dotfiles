---
name: ship-check
description: >-
  Run a pre-ship verification pass before opening a PR or landing changes:
  full automated checks, risk-based live/visual/platform verification, diff
  sanity check, optional cross-model review via delegate_task when requested,
  and a concise verification receipt. Use when asked to ship, land, open a PR,
  or confirm work is ready to ship, or when named ship-check.
---

# Ship check

Verify that a change is genuinely ready to ship before committing, opening a PR, or merging.

**Trivial fast path:** For docs, README, copy, asset-only, or 1-line config edits, run automated checks if the repo has them, sanity-check the diff, skip live verification, and give a one-line verification summary.

## 1. Automated checks

Run the repository's full check command (`pnpm check`, `bun run check`, `make lint && make test`, `hugo --gc`, etc.) and confirm it passes cleanly on the current working tree. Do not bypass hooks or ignore flaky failures—investigate or report them. If the full check already passed on this exact working tree, cite that result instead of re-running it.

## 2. Risk-based live verification

Inspect the changed files and run the matching real-world check instead of relying on unit tests alone:

- **Web UI, CSS, or loading states**: verify rendered output in a real browser at desktop and mobile viewports (including a hard reload for initial loading/skeleton transitions). For public websites, check Lighthouse when touching assets, fonts, or layout.
- **CLI or TUI rendering**: capture rendered terminal output and verify layout, colors, and markdown/code styling directly.
- **Platform, installer, or service logic** (`launchd`, `systemd`, `install.sh`, binary packaging, OS-specific adapters): run an end-to-end check on every affected OS target (e.g., Linux VM via VMPal and macOS).
- **Migrations, auth, or API contracts**: confirm migrations apply cleanly from scratch and shared contract/types match runtime behavior.

If the user reserved manual testing or an environment is unavailable, state clearly what could not be verified live.

## 3. Diff sanity check

Review `git diff` (or `jj diff`) against the base branch for:

- Unrelated edits, stray debug output, or leftover files.
- Oversized modules (> ~500 lines mixing multiple concerns) that should be split cleanly.
- Dead code, unused exports, narrating comments, or implementation-coupled/duplicate tests.

## 4. Cross-model review (only when requested)

Run a fresh-context review only if the user explicitly asks for a cross-model or code review. Do not run it on your own.

1. Call `orchestrator_capabilities` (if not already called in this thread) and pick a **different** model/provider than the one that authored the code (for example, Claude Opus on high reviewing Gemini, or Gemini reviewing Claude).
2. Launch a read-only `delegate_task` with the branch/diff context, asking specifically for:
   - Correctness bugs and unhandled edge cases
   - Platform or runtime assumptions not covered by tests
   - Test quality (behavior vs. implementation coupling, missing high-value cases)
   - Concrete simplification opportunities

   Give the reviewer the original request and acceptance criteria. Ask it to think independently and not trust the author's claims.
3. Verify each finding before fixing it. Fix valid findings yourself and re-run Step 1. Stop after two review rounds and report anything unresolved. If a finding is a false positive or out of scope, note why briefly.

## 5. Verification receipt

Include a short receipt in the PR description (or final reply if no PR):

- **Checks**: exact command run and result (including test count).
- **Live verification**: what was verified in browser/terminal/VM (or why skipped).
- **Review**: cross-model reviewer thread link (verbatim) and findings addressed (omit if not requested).
- **Manual follow-up**: anything the user still needs to test, or `none`.
