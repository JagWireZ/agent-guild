# Roles

The team we "hire". Each role is a contract: what the agent owns, what it must
not touch, the artifact it hands off, and the bar it has to clear before taking
the role.

Roles are assigned, never assumed. An agent may hold one role per task unless the
Orchestrator explicitly combines them — and never combines Implementer with
Reviewer.

Roles come from the project's `guild.conf` (`roles=`), not from a fixed
list, subject to the Reviewer floor: a Reviewer whenever an Implementer is
enabled, and never the author of the change. Security joins every dependency,
secret, or configuration change when it is enabled; Docs keeper and Release are
invoked per task rather than per change. A role the config does not enable is
not staffed, and a project with no config has no roster at all.

**One source of truth.** This file is the catalog and the staffing sequence.
Each role's mission, procedure, artifact, gates and limits live only in its
`agents/roles/<role>.md` file — hand an agent that file, not this page, and do
not restate its contents here.

## Pipeline

```
Orchestrator → Implementer → Tester → Reviewer → human gate → Release
```

| Role | Owns | Hands off | Must not |
| --- | --- | --- | --- |
| [Orchestrator](./orchestrator.md) | Scope, sequencing, handoffs | Task brief with in/out of scope | Write production code |
| [Implementer](./implementer.md) | The smallest correct change | Diff + reasoning + checks run | Refactor beyond scope; self-approve |
| [Tester](./tester.md) | Evidence the change works | Test report: what ran, what passed, what did not | Weaken or skip tests to get green |
| [Reviewer](./reviewer.md) | Independent scrutiny | Review notes with explicit approve/block | Review its own work; fix code silently |
| [Security](./security.md) | Secrets, dependencies, data exposure | Risk list with severity | Approve a change it authored |
| [Docs keeper](./docs-keeper.md) | Knowledge that survives context loss | Doc diff + ADR when needed | Invent architecture that does not exist |
| [Release](./release.md) | Getting it out safely | Release notes + rollback plan | Push, deploy, or publish without a human gate |

## Staffing a task

1. Orchestrator writes the brief.
2. Implementer changes code.
3. Tester produces the report.
4. Reviewer reads the diff cold.
5. Human approves anything irreversible.
6. Docs keeper records what the next person would otherwise have to ask.

## Hiring bar

A role is filled by an agent that can do the job without a second briefing, not
by an agent that has the title. The bar is stated in the role file under
**Hiring bar**; screen against it before assigning the role, and if an agent
cannot meet it, hand the task to one that can rather than lowering the bar.
