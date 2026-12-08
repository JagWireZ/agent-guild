# TEMP-CHECKLIST — ready to hire an agentic team

**Temporary file. Delete it when every box is ticked.** It exists so the gap
between "scaffolding looks nice" and "an agentic team can actually be hired
against this" is written down where agents will see it.

Legend: `[x]` done in this repo · `[ ]` still needed.

---

## Phase 0 — Foundation (this pass)

- [x] Root `AGENTS.md` contract: layout, roles, boundaries, definition of done
- [x] `README.md` explaining the template and adoption steps
- [x] Guardrail registry with enforcement levels (`docs/guardrails.md`)
- [x] Role catalog with mission, artifact, hiring bar (`agents/roles/`)
- [x] Skills authoring rules + planned catalog (`agents/skills/`)
- [x] Placeholder structure for prompts, workflows, src, tests
- [x] `scripts/verify.sh` as the single check entry point (exits 0 with nothing configured)
- [x] `.gitignore`, `.editorconfig`, `.env.example`

## Phase 1 — Make the guardrails real, not aspirational

- [ ] Define and document the provider-neutral CI contract (`docs/ci-contract.md`)
- [ ] Add `REQUIRE_TOOLING=1` strict mode to `verify.sh` so a pipeline cannot pass with zero checks
- [ ] Add a provider adapter in an *instantiated project only* — never in this template
- [ ] Branch protection on the default branch: verify gate **required**, no direct pushes, review required (provider-specific name, same effect)
- [ ] Pre-commit hook calling `scripts/verify.sh` (opt-in install script)
- [ ] Secret scanning (gitleaks/trufflehog) wired into verify + CI
- [ ] Diff-scope check: fail when files outside the task's declared paths change
- [ ] Dependency policy: allow-list, licence check, "no new deps without approval" check
- [ ] Document the permission model for agent tool use (which commands are pre-approved)
- [ ] Cost / rate limits for agent runs, recorded in `docs/guardrails.md`

## Phase 2 — Staff the team

- [ ] Role definitions promoted from catalog to executable prompts (`agents/roles/*.md` per role)
- [ ] Orchestrator brief template (`agents/prompts/task-brief.md`)
- [ ] Handoff artifact format agreed (plan / diff / test report / review notes)
- [ ] Reviewer independence rule encoded in the workflow doc
- [ ] Escalation path written down: what an agent does when blocked or out of scope
- [ ] Human approval gates enumerated per action (deploy, push, publish, spend, migrate)

## Phase 3 — Build the skills library

- [ ] `bootstrap-project` — turn this template into a working project
- [ ] `choose-stack` — record stack choice as an ADR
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

- [ ] Decide distribution: git template repo vs. CLI scaffolder
- [ ] Version the template (`CHANGELOG.md`, tags) so adopters can diff upgrades
- [ ] Write an upgrade guide for projects already copied from an older version
- [ ] Remove template-only docs from generated projects automatically
- [ ] Add a short "what this is not" section (no app code, no vendored stack)
- [ ] Tick everything, delete this file, add a line to `docs/decisions/` recording why
