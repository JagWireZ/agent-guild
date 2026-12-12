# prompts/

Task prompts that can be handed to an agent as-is. One file per recurring task.

A good prompt here is self-contained: an agent with only this file, `CREW.md`,
and the repo should finish without asking a question. Include the inputs, the
acceptance check, and the files it is allowed to touch.

They are written from a **role's** point of view (`agents/roles/`) and should name
the skill they expect the agent to load.

## Catalog

| Prompt | Role | Purpose |
| --- | --- | --- |
| [`task-brief.md`](./task-brief.md) | Captain | Template: scope, declared paths, slices with acceptance commands, human gates, limits |
| [`test-report.md`](./test-report.md) | Gauntlet / Builder | Template: verdict, commands with exit status, what was not run, artifact path |
| [`review.md`](./review.md) | Inspector | Template: verdict, findings, commands with exit status, what was not run, artifact path |
| [`acceptance-report.md`](./acceptance-report.md) | Scout | Template: Ready / Blocked / Incomplete mapped to PASS / FAIL / BLOCKED, environment, steps, artifact path |

Every report carries the four slots `scripts/check-handoff.sh` reads
(`docs/guardrails.md` §6): `Verdict:`, `exit=<n>`, `Not run:` and the artifact
path under `.crew/tasks/<task>/`.

The Phase 1 and Phase 3 work orders that built this crew now live in
[`docs/template-history/`](../../docs/template-history/); they are crew-internal
history, not tasks a host inherits.
