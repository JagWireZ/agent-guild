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
| [`make-guardrails-enforced.md`](./make-guardrails-enforced.md) | Orchestrator | Phase 1 brief: strict mode, pre-commit hook, diff-scope check, and the human gates in front of secret scanning and dependency policy |
| [`build-skills-library.md`](./build-skills-library.md) | Orchestrator | Phase 3 brief: all eleven skills, each run once end to end in the H13 scratch project before it can be marked `Active` |
