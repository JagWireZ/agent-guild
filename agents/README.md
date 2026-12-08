# agents/

Reusable agent assets. Keep these current: a stale skill is worse than none.

| Directory   | Contents                                                      |
| ----------- | ------------------------------------------------------------- |
| `prompts/`  | Self-contained task prompts with inputs and done criteria      |
| `skills/`   | Multi-step procedures an agent can follow end to end           |
| `workflows/`| Repeatable sequences with checkpoints (release, triage, migration) |

## Writing one

1. Name it after the outcome: `add-database-migration.md`, not `db-stuff.md`.
2. State scope and non-goals in the first two lines.
3. Give exact commands, not descriptions of commands.
4. End with the check that proves it worked.
5. Link any `docs/` page it depends on.

Community skills installed with `npx skills add <owner/repo> --skill <name>`
land in `.agents/skills/`; do not hand-edit those — pin them instead.

## Template

```markdown
# <Outcome>

Scope: <what this covers>. Not in scope: <what it must not touch>.

## Inputs

- <files, env vars, prior state>

## Steps

1. Run `<command>`.
2. Edit `<file>` so that <observable result>.

## Done when

- `<command>` exits 0 and <check> shows <expected output>.
- `./scripts/verify.sh` passes.
```
