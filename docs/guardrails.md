# Guardrails

Guardrails are the rules that keep agent work reviewable, reversible, and honest.
They are only worth writing down if each one names **how it is enforced**. This
document is the registry: every rule, its level, and its owner.

## Enforcement levels

| Level | Meaning | Breaking it means |
| --- | --- | --- |
| **Enforced** | A command fails, or the action is technically impossible without a human | `scripts/verify.sh` exits non-zero, or the action was blocked |
| **Documented** | Written here and in `AGENTS.md`; a human reviews the diff | Reviewer must call it out explicitly |
| **Advisory** | Guidance and taste; not mechanically checked | Discussed in review, not a failure |

Never upgrade a rule to "enforced" without a command that proves it, and never
leave a rule labelled "enforced" after its check is removed.

## Registry

### 1. Scope

- **Stay in scope.** Only what the task requires; unrelated cleanup is a separate
  request. — *Documented*
- **No unrequested dependencies, services, or infrastructure.** Adding a
  third-party service requires the human to approve it, including cost. — *Documented*
- **One logical change per commit.** — *Advisory*

### 2. Blast radius

- **Repository-confined.** No reads or writes outside the repository unless the
  human gives an exact path. — *Documented*
- **No history surgery.** No force-push, commit rewriting, or deleting others'
  work without explicit instruction. — *Documented*
- **Irreversible external effects need a human gate:** deploys, pushes to shared
  branches, publishing, real-data migrations, spend. — *Documented*
- **Destructive commands are never run to "clean up"** (`rm -rf`, `DROP`,
  `git reset --hard`). — *Documented*

### 3. Secrets and data

- **No secrets in the repo.** `.env` is git-ignored; required keys are documented
  by name in `.env.example`. — *Enforced by `.gitignore`; patterns only, not a
  scanner*
- **No real user data in fixtures, tests, or logs.** — *Documented*
- **Secret scanning in CI.** — *Planned, not enforced*

### 4. Truthfulness

- **Never claim a check you did not run.** Report skipped, failed, and unrun
  checks explicitly. — *Documented*
- **No false "done".** The definition of done in `AGENTS.md` is the only bar. — *Documented*
- **No weakening of checks to make them pass** (skipped tests, relaxed
  assertions, error swallowing, lint suppressions). If the requested behavior
  needs it, say so and verify that behavior directly. — *Documented*
- **Unverified is stated as unverified.** A UI change not looked at is reported
  as not viewed. — *Documented*

### 5. Verification

- **One entry point.** `./scripts/verify.sh` must pass before "done". — *Enforced*
- **Any pipeline runs the same command.** A CI adapter does checkout + `bash ./scripts/verify.sh`; discovery logic is never duplicated in YAML, and providers are never committed to the template. — *Documented*
- **A required gate blocks merges.** Provider-specific: required status check / branch policy. — *Documented, not enforced here*
- **Checks run on the final state**, after the last edit. — *Documented*
- **Verification stays proportional** to the change; no broad suites for a typo.
  — *Advisory*
- **Pre-commit hook running `verify.sh`.** — *Planned, not enforced*

### 6. Knowledge

- **Decisions are recorded** in `docs/decisions/` when reversal is expensive. — *Documented*
- **Docs change with the code** they describe. — *Documented*
- **Handoffs carry artifacts**, never verbal summaries. — *Documented*

### 7. Team

- **Reviewer is not the author.** — *Documented, workflow-enforced*
- **Roles are assigned explicitly**; an agent does not self-promote into a role.
  — *Documented*
- **Skills are named** in the final report when used. — *Advisory*

## Gaps

The following are accepted gaps in the baseline. Each is tracked in
`TEMP-CHECKLIST.md`; promote them here as their enforcement lands:

- No secret scanner and no pre-commit hook yet.
- No pipeline executes `verify.sh` automatically: "enforced" currently means "enforced when run". Provider adapters belong to instantiated projects (`docs/ci-contract.md`).
- `verify.sh` exits 0 with zero configured checks, so a pipeline would show green while proving nothing until `REQUIRE_TOOLING` strict mode lands.
- No dependency allow-list or licence check.
- No cost or rate limits on agent tool use.
- No automated review for diff scope (files touched outside the task).

## Changing a guardrail

1. Propose the change and state which rule it affects.
2. If weakening, explain why and what replaces the protection.
3. Update this registry in the same commit; do not leave stale levels.
4. The human approves any change to an *Enforced* rule.
