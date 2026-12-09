# prompts/

Task prompts that can be handed to an agent as-is. One file per recurring task.

A good prompt here is self-contained: an agent with only this file, `AGENTS.md`,
and the repo should finish without asking a question. Include the inputs, the
acceptance check, and the files it is allowed to touch.

They are written from a **role's** point of view (`agents/roles/`) and should name
the skill they expect the agent to load.

## Catalog

| Prompt | Role | Purpose |
| --- | --- | --- |
| [`task-brief.md`](./task-brief.md) | Orchestrator | Template: scope, declared paths, slices with acceptance commands, human gates, limits |

The Phase 1 and Phase 3 work orders that built this template now live in
[`docs/template-history/`](../../docs/template-history/); they are history, not
tasks an adopter inherits.
