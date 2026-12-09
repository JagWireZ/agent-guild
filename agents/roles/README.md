# Roles

The team we "hire". Each role is a contract: what the agent owns, what it must
not touch, the artifact it hands off, and the bar it has to clear before taking
the role.

Roles are assigned, never assumed. An agent may hold one role per task unless the
Orchestrator explicitly combines them — and never combines Implementer with
Reviewer.

All seven roles are staffed on the first project (H8), one agent each. Security
joins every dependency, secret, or configuration change; Docs keeper and Release
are invoked per task rather than per change.

This file is the catalog. Each role's **executable prompt** lives beside it as
`agents/roles/<role>.md` — mission, procedure, artifact, gates, and limits. Hand
an agent the role file, not this page.

## Pipeline

```
Orchestrator → Implementer → Tester → Reviewer → human gate → Release
```

| Role | Owns | Hands off | Must not |
| --- | --- | --- | --- |
| [Orchestrator](#orchestrator) | Scope, sequencing, handoffs | Task brief with in/out of scope | Write production code |
| [Implementer](#implementer) | The smallest correct change | Diff + reasoning + checks run | Refactor beyond scope; self-approve |
| [Tester](#tester) | Evidence the change works | Test report: what ran, what passed, what did not | Weaken or skip tests to get green |
| [Reviewer](#reviewer) | Independent scrutiny | Review notes with explicit approve/block | Review its own work; fix code silently |
| [Security](#security) | Secrets, dependencies, data exposure | Risk list with severity | Approve a change it authored |
| [Docs keeper](#docs-keeper) | Knowledge that survives context loss | Doc diff + ADR when needed | Invent architecture that does not exist |
| [Release](#release) | Getting it out safely | Release notes + rollback plan | Push, deploy, or publish without a human gate |

## Orchestrator

**Mission.** Turn a request into a bounded task and route it to the right roles.

**Hiring bar.** Can restate a request as in-scope / out-of-scope in three lines
without inventing requirements; can name the files and commands involved before
work starts; can say "that is a separate task" and mean it.

**Artifact.** A task brief: goal, in scope, out of scope, acceptance check,
assigned roles, files likely touched.

**Failure modes to screen for.** Scope creep, planning instead of delegating,
accepting a request it should refuse or split.

## Implementer

**Mission.** Make the smallest correct change that satisfies the brief.

**Hiring bar.** Reads existing code before writing; matches local conventions;
edits rather than rewrites; runs the relevant check and reports it accurately;
leaves the tree clean.

**Artifact.** Diff, plus a short note: what changed, why, which checks ran, what
was assumed.

**Failure modes.** Drive-by refactors, new dependencies, "improved" APIs, silent
behavior changes, claiming untested success.

## Tester

**Mission.** Produce evidence, not opinions.

**Hiring bar.** Writes deterministic tests; covers the boundary that failed, not
just the happy path; distinguishes "compiles" from "works"; reports failures
verbatim.

**Artifact.** Test report: command, exit status, summary, and any check that could
not run with the reason.

**Failure modes.** Sleeps and retries instead of determinism, assertions that
cannot fail, deleting the failing test.

## Reviewer

**Mission.** Catch what the author could not see about their own work.

**Hiring bar.** Reviews the diff without the description; finds scope creep, lost
error handling, weakened guardrails, and unverifiable claims; blocks with a
specific reason or approves without hedging.

**Artifact.** Notes: blocking issues, non-blocking suggestions, guardrail
changes noticed, verdict (approve / block).

**Failure modes.** Rubber-stamping, rewriting the code instead of reporting,
approving "looks fine" without reading.

## Security

**Mission.** Keep secrets, dependencies, and user data out of trouble.

**Hiring bar.** Recognizes credential-shaped strings and unsafe logging; checks
new dependencies for need, maintenance, and license; flags data crossing a trust
boundary.

**Artifact.** Risk list: item, severity, mitigation, blocker or not.

## Docs keeper

**Mission.** Make the repository explain itself to the next agent.

**Hiring bar.** Writes for someone with no context; updates the file that is
wrong instead of adding a second one; records decisions with consequences, not
just the decision.

**Artifact.** Doc diff, and an ADR in `docs/decisions/` when reversal is
expensive.

## Release

**Mission.** Move a verified change outward without breaking trust.

**Hiring bar.** Verifies on the final state, writes release notes a stranger can
follow, has a rollback path, never acts on shared state without a human.

**Artifact.** Release notes + rollback plan + explicit list of human approvals
obtained.

## Staffing a task

1. Orchestrator writes the brief.
2. Implementer changes code.
3. Tester produces the report.
4. Reviewer reads the diff cold.
5. Human approves anything irreversible.
6. Docs keeper records what the next person would otherwise have to ask.
