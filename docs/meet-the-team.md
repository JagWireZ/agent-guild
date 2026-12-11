# Meet the Agent Guild

Hire Agent Guild into your software project — a pinned `agent-guild/` submodule,
installed once with `scripts/hire.sh` ([how](./hiring.md)) — to give each part of
a change a clear owner. Start with Captain and describe what you want to change.
Captain turns your request into a brief and brings in the roles the work calls
for.

The roster is per project, not fixed: each project's `guild.conf` names the roles
it staffs ([schema](./crew-config.md)), and each role's full contract — allowed
scope, gates, hiring bar — is in [`agents/roles/`](../agents/roles/README.md).
What follows is the tour, not the contract.

## Captain · Orchestrator

![Captain wearing a navy cap and assigning work on a task board](avatars/captain.png)

Captain works out what success looks like. The task brief sets the scope,
defines acceptance criteria, and identifies who needs to be involved. Captain
assigns the work and coordinates the handoffs.

**Handoff** — A task brief with scope, acceptance criteria, and role assignments.

## Builder · Implementer

![Builder using a driver to assemble a component](avatars/builder.png)

Builder reads the surrounding code, makes the scoped code or configuration
change, and runs the relevant checks.

**Handoff** — The diff, a short explanation of the change, and a record of the
checks run.

## Gauntlet · Tester

![Gauntlet running a diagnostic with pass, skip, and fail indicators](avatars/gauntlet.png)

Gauntlet checks the change against the acceptance criteria, exercises edge
cases, and looks for regressions in existing behavior.

**Handoff** — A test report with the commands run and what passed, failed, or
was skipped.

## Inspector · Reviewer

![Inspector examining a change list with a magnifying glass](avatars/inspector.png)

Inspector reviews Builder's diff independently. The review checks correctness,
looks for changes outside the agreed scope, and checks whether the change
weakens any guardrails.

**Handoff** — An approval or a blocking verdict with specific findings.

## Sentinel · Security

![Sentinel checking a keycard at an access-control terminal](avatars/sentinel.png)

Sentinel reviews dependencies, secrets, configuration, permissions, and data
exposure. Sentinel flags security blockers and explains how to address them.

**Handoff** — Security findings with blockers and suggested mitigations.

## Scribe · Docs Keeper

![Scribe writing an annotation in an open notebook](avatars/scribe.png)

Scribe updates the documentation affected by a change and records significant
architecture decisions, including why the team made them.

**Handoff** — Updated documentation and an architecture decision record when
needed.

## Dispatcher · Release

![Dispatcher using a radio console to hand off a release for approval](avatars/dispatcher.png)

Dispatcher confirms release readiness, prepares release notes and a rollback
plan, and hands the release to the human owner for approval.

**Handoff** — A release package with readiness status, release notes, and
rollback instructions.

## How they work together

For a typical change, Captain briefs Builder, and Builder hands off the diff
and checks. Gauntlet verifies the behavior against the brief, while Inspector
reviews the diff independently. Sentinel and Scribe contribute where the change
affects security or documentation. When a release is needed, Dispatcher
packages it for the human owner, who decides whether to ship.
