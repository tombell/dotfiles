---
name: code-audit
description: >-
  Audit a codebase for dead code, unused exports, unhelpful comments,
  simplification opportunities, and duplicated or implementation-coupled tests.
  Reports a numbered list of concrete findings without editing unless asked.
  Use when asked to audit, simplify, clean up comments, or review code and
  tests for maintainability.
---

# Code audit

Review the codebase for concrete maintainability and simplification wins. Do not edit files unless the user explicitly asks to implement findings.

## Scope

Inspect only the requested area, or the whole repo if unspecified. Focus on four categories:

1. **Dead code and unused exports**: unreferenced functions, types, files, exports, and test-only helpers that exist only to support removed behavior.
2. **Unhelpful comments**: comments that restate the next line, narrate obvious control flow, or are stale. Keep comments that explain *why*, invariants, workarounds, or non-obvious edge cases.
3. **Simplification**: redundant abstractions, duplicated logic worth unifying, overly nested control flow, and non-idiomatic patterns for the repo's language (Swift, TypeScript, Go, Ruby, etc.).
4. **Tests**: duplicate coverage, trivial tests that only mirror implementation details, and brittle mocks where behavioral tests would be clearer.

## Rules

- Verify every "unused" claim across the full repo (including scripts, configs, dynamic imports, and entry points) before listing it.
- Skip speculative style nitpicks and large rewrites with low payoff.
- Order findings by impact-to-effort ratio (quick, high-confidence wins first).

## Output format

Present a numbered list so the user can reply with `"do 1–3, one commit each"` or `"fan out 1–4"`:

1. **Short title** — `path/to/file.ext:line`
   - What is wrong or redundant.
   - Proposed change and expected payoff.
   - Risk / verification needed (low, medium, high).

End with a brief note asking which numbered items (if any) to implement, and whether to commit them individually on a branch or stack them with `gh-stack`.
