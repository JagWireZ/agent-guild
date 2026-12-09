# TEMP-CHECKLIST — ready to hire an agentic team

**Temporary file. Delete it when every box is ticked.** It exists so the gap
between "scaffolding looks nice" and "an agentic team can actually be hired
against this" is written down where agents will see it.

Legend: `[x]` done in this repo · `[ ]` still needed.

---

## Human feedback and decisions

All sixteen rows were answered on 2026-12-09. The **Answer** column is the
record; the choice itself lives in the file named beside it — a decision record
where reversal is expensive, `docs/guardrails.md` where it is policy or limits.

A ticked box still means *implemented*, not *decided*: a decision with no check
behind it leaves its box unticked, and no guardrail is labelled stronger than its
enforcement.

| # | Phase | Decision | Answer | Recorded in |
| --- | --- | --- | --- | --- |
| H1 | P1 | Secret scanner | gitleaks, preinstalled only, `skipped` when absent, no build-time fetch | `decisions/0002` |
| H2 | P1 | Dependency and licence policy | Permissive allow-list, copyleft by owner exception, owner approves every new dependency | `decisions/0003` |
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
| H13 | P4 | Dry-run target | Local scratch directory, synthetic data only | this file |
| H14 | P4 | Success bar | Measure once, then set targets; provisional: ≤30 min to first commit, ≤15 turns per task | this file |
| H15 | P5 | Distribution | Git template repo, SemVer, adopter-facing changelog, tag `v0.1.0` at sign-off | `decisions/0006` |
| H16 | P5 | Sign-off | After the Phase 4 dry runs, qualified: local loop proven, branch policy not | this file |

### Remaining work that needs nothing from you

Agent-executable, though several are gated on a check being written first — the
gate is named where it applies:

- **P3** — all eleven skills, in the order given by
  `agents/prompts/build-skills-library.md`. `Active` needs a real end-to-end run,
  so the phase also waits on the scratch directory H13 permits.
- **P4** — the dry runs and measurements, in a scratch directory outside this
  repository as H13 permits, with synthetic data only.
- **P5** — upgrade guide, automatic removal of template-only docs, the "what this
  is not" section, and `CHANGELOG.md` mechanics (shape decided in `0006`).

---

## Phase 0 — Foundation (complete)

- [x] Root `AGENTS.md` contract: layout, roles, boundaries, definition of done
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
(`skipped` when absent, `1` on a finding, `0` clean), the licence allow-list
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
- [x] Dependency policy: allow-list, licence check, "no new deps without approval" check — *`decisions/0003`; allow-list enforced over installed deps, approval stays a human gate*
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
- [ ] `wire-verify` — teach `verify.sh` a new toolchain
- [ ] `add-feature` — scoped implementation loop with a check
- [ ] `fix-bug` — reproduce → fix → regression test
- [ ] `add-test` — cover existing behavior
- [ ] `review-diff` — cold read checklist
- [ ] `audit-dependencies` — need, maintenance, licence, risk
- [ ] `record-decision` — ADR in five minutes
- [ ] `prepare-release` — notes, rollback, approval log
- [ ] `handoff` — context-preserving transfer between roles
- [ ] Each skill run once end-to-end; only then mark `Active`

## Phase 4 — Validate the template

- [ ] Dry run: use this repo to start a throwaway project, stack to first commit
- [ ] Dry run: introduce a deliberate bug and confirm the skills catch it
- [ ] Dry run: attempt an out-of-scope change and confirm a guardrail trips
- [ ] Measure: time-to-first-commit, agent turns per task, guardrail misses
- [ ] Fix what the dry runs expose, then re-run them
- [ ] Fresh-clone check: `./scripts/verify.sh` passes with no setup

## Phase 5 — Publish the template

- [x] Decide distribution: git template repo vs. CLI scaffolder
- [ ] Version the template (`CHANGELOG.md`, tags) so adopters can diff upgrades
- [ ] Write an upgrade guide for projects already copied from an older version
- [ ] Remove template-only docs from generated projects automatically
- [ ] Add a short "what this is not" section (no app code, no vendored stack)
- [ ] Tick everything, delete this file, add a line to `docs/decisions/` recording why
