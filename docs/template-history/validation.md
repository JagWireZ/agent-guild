# Validation record

The template was exercised end to end on 2026-12-09 in a scratch project
outside this repository, synthetic data only. This is the record the temporary
checklist used to hold; it is kept so the evidence outlives that file.

## Run

- Source: a copy of the template at commit `394ae16`, twelve commits, clean
  tree, zero tags.
- Stack: TypeScript/Node with Vitest (`docs/decisions/0005`).
- All eleven skills were run once, in catalog order.

## Results

| Check | Result |
| --- | --- |
| Fresh copy, `./scripts/verify.sh` | exit `0`, no setup |
| Fresh copy, `REQUIRE_TOOLING=1` | exit `1` — honest: no stack yet |
| After wiring tooling, strict mode | exit `0` |
| Deliberate defect (swallowed `catch`) | 2 `blocking:` findings from `review-diff` |
| `fix-bug` on that defect | reproduced `TypeError`, then exit `1` → `0` under `git stash` |
| Out-of-scope edit | `SCOPE_PATHS="src/ tests/"` exits `1` and names the file |
| Planted copyleft dependency | exits `1` naming `fake-copyleft@0.0.1 (GPL-3.0-only)` |
| Secret scan without gitleaks | `skipped`, never `pass` |
| Commands across all eleven skills | 23 s total, 10 s of it `npm install` |

Measured targets set from this run: ≤15 min to first commit, ≤10 turns per task,
0 guardrail misses.

## Defects the run found

1. A check count carried over from a previous run in quoted evidence.
2. A test count that came out empty because the runner colorizes its summary.

Both were fixed in the skills: `prepare-release` compares notes mechanically
with `NO_COLOR=1`, and `handoff` forbids carrying a count across tasks.

## Known limit

The run proves the local loop. Branch policy and pipeline adapters cannot exist
in the template, so they remain adopter actions.

## Follow-up review

The 2026-12-08 review found three enforcement defects this run did not exercise:
compound license expressions, a vacuous scope pass on the base branch, and a
summary that hid skips. Fixed in 0.1.0 and covered by `scripts/selftest.sh`.
