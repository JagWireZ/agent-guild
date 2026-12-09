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
| `bootstrap-project` | Orchestrator | Empty repo, no stack chosen | Active |
| `choose-stack` | Orchestrator + Docs keeper | Before the first line of code | Active |
| `wire-verify` | Implementer | New tooling added; `verify.sh` must learn it | Active |
| `add-feature` | Implementer | Scoped feature request | Active |
| `fix-bug` | Implementer + Tester | Reproducible defect | Active |
| `add-test` | Tester | Behavior exists without coverage | Active |
| `review-diff` | Reviewer | Before any merge | Active |
| `audit-dependencies` | Security | New dependency proposed | Active |
| `record-decision` | Docs keeper | Expensive-to-reverse choice | Active |
| `prepare-release` | Release | Verified change ready to ship | Active |
| `handoff` | Any | Task moves between roles | Active |

Statuses: `Planned` → `Draft` → `Active`. Do not list a skill as `Active` until
it has been run successfully at least once; an untested skill is an assertion.

## Sequence for the first project

A first project walks the thin loop in this order:

1. `bootstrap-project`
2. `choose-stack`
3. `wire-verify`
4. `add-feature`
5. `review-diff`

The other six are authored in the same pass and cover the rest of the loop;
`docs/template-history/build-skills-library.md` is the work order. An adopter
who does not want a skill deletes its file — nothing loads automatically.

Every status stays `Planned` until its skill has been executed once. Eleven
skills are written up front because an untested skill is an assertion, not a
skill, and a library that has never run cannot be trusted to run.

## Stack notes

Skills call `./scripts/verify.sh --only <check>`; the command that check runs is
stack-specific and lives in `agents/skills/stacks/<stack>.md`. `--only test` is
the portable alias: it selects whichever test runner `verify.sh` discovered.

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
