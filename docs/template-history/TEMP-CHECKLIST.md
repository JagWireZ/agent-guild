# TEMP-CHECKLIST — ready to hire an agentic team

**Temporary file, retired into `docs/template-history/`.** Delete it when every
agent-executable box is ticked. Nothing in the live tree links to it —
`scripts/check-docs.sh` excludes this directory — so deleting it breaks no
reference. The dry-run evidence lives in `docs/template-history/validation.md`.

Legend: `[x]` done in this repo · `[ ]` still needed.

---

## Human feedback and decisions

All sixteen rows were answered on 2026-12-09. The **Answer** column is the
record; the choice itself lives in the file named beside it — a decision record
where reversal is expensive, `docs/guardrails.md` where it is policy or limits.

A ticked box still means *implemented*, not *decided*: a decision with no check
behind it leaves its box unticked, and no guardrail is labeled stronger than its
enforcement.

| # | Phase | Decision | Answer | Recorded in |
| --- | --- | --- | --- | --- |
| H1 | P1 | Secret scanner | gitleaks, preinstalled only, `skipped` when absent, no build-time fetch | `decisions/0002` |
| H2 | P1 | Dependency and license policy | Permissive allow-list, copyleft by owner exception, owner approves every new dependency | `decisions/0003` |
| H3 | P1 | Pre-approved commands | Local installs, checks and commits free; network, push, deploy, destructives, migrations, spend ask first | `guardrails.md` §8 |
| H4 | P1 | Cost and rate limits | 3 attempts per check, 40 turns per task, daily spend cap you set before the run | `guardrails.md` §8 |
| H5 | P1 | Diff-scope posture | Opt-in blocking: agent proposes paths, you approve, check blocks when `SCOPE_PATHS` is set | `guardrails.md` §1 |
| H6 | P1 | Hosting and CI provider | GitHub Actions **and** GitLab CI; thin adapter per host, same branch policy on each | `decisions/0004` |
| H7 | P1 | Default branch | Keep `master`; examples must not be "fixed" to `main` | `decisions/0004` |
| H8 | P2 | Roles staffed | All seven, one agent each; never Implementer + Reviewer on one change | `agents/roles/README.md` |
| H9 | P2 | Handoff and escalation | Plan is the brief, evidence is the closing message; blocked = stop, report, two options, wait | `guardrails.md` §6, `agents/workflows/` |
| H10 | P2 | Approval gates | All five stay with you: deploy, push, publish, spend, real-data migration | `guardrails.md` §2 |
| H11 | P3 | First-project stack | TypeScript/Node + Vitest, `license-checker`; the template itself stays neutral | `decisions/0005` |
| H12 | P3 | Skills first | All eleven authored in one pass and each run once before `Active` — an untested skill is an assertion; the thin five (`bootstrap-project`, `choose-stack`, `wire-verify`, `add-feature`, `review-diff`) stay the first-project sequence, and adopters opt out by deleting a file | `agents/skills/README.md` |
| H13 | P4 | Dry-run target | Local scratch directory, synthetic data only | `docs/template-history/validation.md` |
| H14 | P4 | Success bar | Measured 2026-12-09, then set: **≤15 min to first commit, ≤10 turns per task, 0 guardrail misses**. The commands themselves are cheap — 23 s total for all eleven skills on a fresh project, 10 s of it `npm install`; the budget is reading the contract and reviewing diffs, not running checks. Provisional ≤30 min / ≤15 turns was not violated | `docs/template-history/validation.md` |
| H15 | P5 | Distribution | Git template repo, SemVer, adopter-facing changelog, the release tag at sign-off | `decisions/0006` |
| H16 | P5 | Sign-off | After the Phase 4 dry runs, qualified: local loop proven, branch policy not | this file |

### Remaining work that needs nothing from you

None for the agent. The upgrade notes are in `CHANGELOG.md`; template-only files
live in `docs/template-history/`; the release tag is the human release gate.

---

## Phase 0 — Foundation (complete)

- [x] Root contract (`CREW.md`): layout, roles, boundaries, definition of done
- [x] `README.md` explaining the template and adoption steps
- [x] Guardrail registry with enforcement levels (`docs/guardrails.md`)
- [x] Role catalog with mission, artifact, hiring bar (`agents/roles/`)
- [x] Skills authoring rules + planned catalog (`agents/skills/`)
- [x] Placeholder structure for prompts, workflows, src, tests
- [x] `scripts/verify.sh` as the single check entry point (exits 0 with nothing configured)
- [x] `.gitignore`, `.editorconfig`, `.env.example`

## Phase 1 — Make the guardrails real, not aspirational (closed 2026-12-09)

Planned as slices, with roles and human gates: `agents/prompts/make-guardrails-enforced.md`.
Every check that can exist in this repository is implemented and was re-run on
the committed tree (`36a95a5`) on 2026-12-09: strict mode (`0` default, `1` with
no tooling and `REQUIRE_TOOLING=1`, `0` once a project script exists), the
pre-commit hook (blocks a failing commit, allows a passing one), gitleaks
(`skipped` when absent, `1` on a finding, `0` clean), the license allow-list
(`3` = skipped with no dependency tree), and the opt-in diff scope (`0` inside,
`1` naming the offending file). The two adopter actions stay unticked: a
pipeline adapter and branch protection cannot exist in this repository, so they
are handed to the adopter, not deferred work here.

- [x] Define and document the provider-neutral CI contract (`docs/ci-contract.md`)
- [x] Add `REQUIRE_TOOLING=1` strict mode to `verify.sh` so a pipeline cannot pass with zero checks
- [ ] Add a provider adapter in an *instantiated project only* — never in this template — *adopter action; cannot be ticked here; H6 means GitHub Actions and GitLab CI, so two adapters*
- [ ] Branch protection on the default branch: verify gate **required**, no direct pushes, review required (provider-specific name, same effect) — *adopter action; cannot be ticked here; must be set on each host*
- [x] Pre-commit hook calling `scripts/verify.sh` (opt-in install script)
- [x] Secret scanning (gitleaks) wired into verify + CI — *`decisions/0002`; preinstalled only, `skipped` when absent*
- [x] Diff-scope check: fail when files outside the task's declared paths change — *opt-in via `SCOPE_PATHS` per H5*
- [x] Dependency policy: allow-list, license check, "no new deps without approval" check — *`decisions/0003`; allow-list enforced over installed deps, approval stays a human gate*
- [x] Document the permission model for agent tool use (which commands are pre-approved)
- [x] Cost / rate limits for agent runs, recorded in `docs/guardrails.md`

## Phase 2 — Staff the team (complete)

- [x] Role definitions promoted from catalog to executable prompts (`agents/roles/*.md` per role)
- [x] Orchestrator brief template (`agents/prompts/task-brief.md`)
- [x] Handoff artifact format agreed (plan / diff / test report / review notes)
- [x] Reviewer independence rule encoded in the workflow doc
- [x] Escalation path written down: what an agent does when blocked or out of scope
- [x] Human approval gates enumerated per action (deploy, push, publish, spend, migrate)

## Phase 3 — Build the skills library

- [x] `bootstrap-project` — turn this template into a working project
- [x] `choose-stack` — record stack choice as an ADR
- [x] `wire-verify` — teach `verify.sh` a new toolchain
- [x] `add-feature` — scoped implementation loop with a check
- [x] `fix-bug` — reproduce → fix → regression test
- [x] `add-test` — cover existing behavior
- [x] `review-diff` — cold read checklist
- [x] `audit-dependencies` — need, maintenance, license, risk
- [x] `record-decision` — ADR in five minutes
- [x] `prepare-release` — notes, rollback, approval log
- [x] `handoff` — context-preserving transfer between roles
- [x] Each skill run once end-to-end; only then mark `Active`

## Phase 4 — Validate the template (closed 2026-12-09)

Run three times end to end in a scratch project outside this repository (H13),
synthetic data only. The recorded run is the third: a fresh project copied from
`394ae16`, twelve commits, clean tree, zero tags, ending with all eleven skills
run once in order.

- [x] Dry run: use this repo to start a throwaway project, stack to first commit — *copy, `git init`, first commit; `./scripts/verify.sh` → `0`, `REQUIRE_TOOLING=1` → `1` (honest: no stack yet)*
- [x] Dry run: introduce a deliberate bug and confirm the skills catch it — *a swallowed `catch` drew 2 `blocking:` findings from `review-diff` at `src/parse-count.ts:6-7`; `fix-bug` reproduced `TypeError: Reduce of empty array with no initial value`, then `1` → `0` under `git stash`*
- [x] Dry run: attempt an out-of-scope change and confirm a guardrail trips — *`SCOPE_PATHS="src/ tests/"` → `0` inside, `1` naming `docs/architecture.md`, and `1` again naming `fake-copyleft@0.0.1 (GPL-3.0-only)`*
- [x] Measure: time-to-first-commit, agent turns per task, guardrail misses — *commands total 23 s across the eleven skills (wire-verify 10 s, the rest ≤3 s); 0 guardrail misses in four probes; 4/4 planted defects caught. Targets set in H14*
- [x] Fix what the dry runs expose, then re-run them — *two defects, both in quoted evidence: the check count was carried over from a previous run, then the suite count came out empty because the runner colorizes its summary. `prepare-release` now requires a mechanical compare of notes against the run (`NO_COLOR=1`), `handoff` forbids carrying a count across tasks; both slices re-ran and quote `All 3 check(s) passed.` / `Tests 6 passed (6)`*
- [x] Fresh-clone check: `./scripts/verify.sh` passes with no setup — *`git clone` → 48 files, no `node_modules`, clean tree, `./scripts/verify.sh` → `0`, `REQUIRE_TOOLING=1` → `1`*

## Phase 5 — Publish the template

- [x] Decide distribution: git template repo vs. CLI scaffolder
- [x] Version the template: `CHANGELOG.md` and `.template-version` (0.1.0); the release tag is the human release gate
- [x] Write an upgrade guide for projects already copied from an older version — the "Upgrade notes" in `CHANGELOG.md`
- [x] Remove template-only docs from generated projects automatically — one directory, `docs/template-history/`, plus this file; the README names the one-step removal
- [x] Add a short "what this is not" section (no app code, no vendored stack)
- [ ] Tick every agent-executable box; adopter actions stay in `README.md`. Delete this file when done: nothing in the live tree links to it.
