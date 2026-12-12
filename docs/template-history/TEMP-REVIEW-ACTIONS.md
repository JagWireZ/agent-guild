# TEMP-REVIEW-ACTIONS

**Temporary working file, retired into `docs/template-history/` on 2026-12-10.**
Action list derived from the 2026-12-08 review, verified against the tree on
2026-12-09. Delete when every applicable box is ticked. Reproductions ran in
scratch copies; no tracked file was touched by the review.

Legend: `[x]` done · `[ ]` open · `[-]` declined / deferred with a reason.

## P0 — enforcement bugs

- [x] **1. License expression parser** — `scripts/check-licenses.sh`
  - Root cause: `printf '%s'` with no trailing newline made `read` drop the last
    term; stripping parentheses broke SPDX precedence.
  - Fix: recursive-descent parser over `WITH` > `AND` > `OR` with parentheses,
    fail-closed on leftovers; single human names canonicalized first.
  - Verified: `MIT AND GPL-3.0` → 1; `GPL-3.0 AND MIT` → 1;
    `MIT AND ISC AND GPL-3.0` → 1; `(MIT OR Apache-2.0) AND GPL-3.0` → 1;
    `GPL-3.0 OR MIT` → 0; `GPL-3.0-only` → 1; `Apache-2.0 WITH LLVM-exception`
    → 0; `MIT License` and `ISC License (ISCL)` → 0.
- [x] **2. Scope base and paths** — `scripts/check-scope.sh`
  - Default is `git merge-base HEAD origin/master`, then `master`, then
    `origin/HEAD`; `--base` beats `SCOPE_BASE` beats the default.
  - A clean tree at `HEAD` exits 1 with "nothing to compare".
  - Paths are read NUL-delimited with `core.quotepath=false`.
  - Verified: out-of-scope commit on `master` → 1; `src/café x.txt` → 0;
    clean tree at base → 1.
- [x] **3. Summary counts skips** — `scripts/verify.sh`
  - Verified: 1 pass + 2 skips prints `passed 1, skipped 2, failed 0` and never
    "All ... passed".
- [x] **4. `scripts/selftest.sh`** — 26 cases, wired into `verify.sh`.
  - Verified: 26 passed, 0 failed, 0 skipped; each pre-fix behavior was made to
    fail before it passed.

## P1 — publishing correctness

- [x] **5. `LICENSE`** — MIT, inside the repo's own allow-list.
- [x] **6. Cleanup contract** — README steps 5–6 and `bootstrap-project.md`
      step 5 now say the same thing: the history directory and the checklist are
      removed in one step, or kept; nothing depends on them.
- [x] **7. Remove `H<n>` dependencies** — all live references replaced with ADR
      or guardrail pointers; evidence preserved in
      `docs/template-history/validation.md`; `scripts/check-docs.sh` now fails on
      a stale reference. Historical briefs cite them as provenance and are
      excluded by design.
- [x] **8. Phase 5 exit criterion** — reworded to "tick every agent-executable
      box; adopter actions stay in the README".
- [x] **9. `CHANGELOG.md` and `.template-version`** — 0.1.0 entry with upgrade
      notes. **The release tag is not created**: it is the human release gate.
- [x] **10. Template-construction briefs** → `docs/template-history/`, with a
      README explaining the one-step removal.

## P2 — make the labels true

- [x] **11. Reviewer independence** — relabeled `Documented`, with the missing
      workflow stated in the registry.
- [x] **12. gitleaks invocation** — current `dir` form with a `detect --no-git`
      fallback for pre-8.19 binaries; ADR 0002 now separates the working-tree
      gate from history scanning.
- [x] **13. License exception path** — `WITH` supported (`llvm-exception`), and
      ADR 0003 records the owner-exception path for other valid ids.
- [x] **14. `scripts/check-docs.sh`** — links, ADR index, skill and role
      catalogs, `CREW.md` layout, stale references.
- [x] **15. Role catalog duplication** — table and staffing sequence only;
      missions and hiring bars live in the role files.
- [x] **16. Stack-neutral skills** — `verify.sh --only <check>` (with `test` as
      the portable alias) plus `agents/skills/stacks/node.md`.
- [x] **17. Strict-mode hole** — `REQUIRE_TOOLING=1` now also requires a test
      check.
- [x] **18. Branch convention** — `agent/<role>/<task>`, one worktree per
      concurrent agent, per-task `SCOPE_BASE`.

## P3 — deferred

- [-] **19. Hook verifies staged index** — needs a stash/checkout dance; the
      opt-in hook is documented as working-tree only for now.
- [-] **20. Prompt-injection guidance** — worth writing, after the first release.
- [-] **21. `--json`/JUnit, timeouts, more package managers** — depth, not
      correctness.
- [-] **22. Task tiers, crash-safe handoff, run log** — depth.
- [-] **23. Second-stack proof (Python)** — after the enforcement layer is
      trustworthy.
- [-] **24. CI adapters as inert files** — declined: duplicates
      `docs/ci-contract.md` and invites drift.

## Verification run

```
./scripts/check-docs.sh        # 0 — links, decisions, catalogs, layout, refs
./scripts/selftest.sh          # 0 — 26 passed, 0 failed, 0 skipped
./scripts/verify.sh            # 0 — passed 2, skipped 2, failed 0
REQUIRE_TOOLING=1 ./scripts/verify.sh   # 1 — expected: no stack in the template
```

Not run here: gitleaks (not installed), so the scan path is covered by the
fallback logic and the selftest's skip assertions, not by a real finding.

## Remaining human gate

- Create the release tag once the changes are committed.
- Commit the change set: the tree is currently modified but uncommitted.
