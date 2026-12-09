# skills/

Procedures agents load **on demand**, not by default. A skill is worth writing
when an agent has had to figure out the same thing twice.

## Rules

- One skill = one outcome = one file.
- Name it after the outcome: `add-migration.md`, not `db-notes.md`.
- State scope and non-goals in the first two lines.
- Give exact commands, not descriptions of commands.
- The last step must be a check that proves the skill worked.
- Link the `docs/` page it depends on instead of restating it.
- Record which role normally owns it.

Community skills installed with `npx skills add <owner/repo> --skill <name>` land
in `.agents/skills/`; pin them there rather than hand-editing.

## Catalog

| Skill | Owner role | Trigger | Status |
| --- | --- | --- | --- |
| `bootstrap-project` | Orchestrator | Empty repo, no stack chosen | Planned |
| `choose-stack` | Orchestrator + Docs keeper | Before the first line of code | Planned |
| `wire-verify` | Implementer | New tooling added; `verify.sh` must learn it | Planned |
| `add-feature` | Implementer | Scoped feature request | Planned |
| `fix-bug` | Implementer + Tester | Reproducible defect | Planned |
| `add-test` | Tester | Behavior exists without coverage | Planned |
| `review-diff` | Reviewer | Before any merge | Planned |
| `audit-dependencies` | Security | New dependency proposed | Planned |
| `record-decision` | Docs keeper | Expensive-to-reverse choice | Planned |
| `prepare-release` | Release | Verified change ready to ship | Planned |
| `handoff` | Any | Task moves between roles | Planned |

Statuses: `Planned` → `Draft` → `Active`. Do not list a skill as `Active` until
it has been run successfully at least once.

## Sequence for the first project

Prove a thin loop before authoring the rest (H12):

1. `bootstrap-project`
2. `choose-stack`
3. `wire-verify`
4. `add-feature`
5. `review-diff`

The remaining six are written when a task calls for them. Five skills run end to
end are worth more than eleven asserted ones, so every status stays `Planned`
until its skill has actually been executed once.

## Template

```markdown
# <Outcome>

Scope: <what this covers>. Not in scope: <what it must not touch>.
Owner role: <role from agents/roles/>.

## Inputs

- <files, env vars, prior state>

## Steps

1. Run `<command>`; expect <output>.
2. Edit `<file>` so that <observable result>.

## Done when

- `<command>` exits 0 and <check> shows <expected output>.
- `./scripts/verify.sh` passes.
```
