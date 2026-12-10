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

## Machine-readable header

Every skill file opens with a block the validator reads, so
`scripts/check-crew.sh` never has to guess from prose:

```markdown
<!-- crew-skill
owner: implementer tester
stacks: any
-->
```

- `owner:` one or more role names from `agents/roles/`, space-separated, or
  `any`. A role may only be configured with a skill that names it or says `any`.
- `stacks:` stack notes that apply, from `agents/skills/stacks/`, or `any`.

A skill listed in `guild.conf` with no block, an empty `owner:` or
`stacks:` line, or an owner that does not match the configured role fails the
`crew` check. The format and the keys are in
[`../../docs/crew-config.md`](../../docs/crew-config.md).

## Catalog

| Skill | Owner role | Trigger | Node | Python |
| --- | --- | --- | --- | --- |
| `bootstrap-project` | Orchestrator | Empty repo, no stack chosen | Active | Draft |
| `choose-stack` | Orchestrator + Docs keeper | Before the first line of code | Active | Draft |
| `wire-verify` | Implementer | New tooling added; `verify.sh` must learn it | Active | Draft |
| `add-feature` | Implementer | Scoped feature request | Active | Draft |
| `fix-bug` | Implementer + Tester | Reproducible defect | Active | Draft |
| `add-test` | Tester | Behavior exists without coverage | Active | Draft |
| `review-diff` | Reviewer | Before any merge | Active | Draft |
| `audit-dependencies` | Security | New dependency proposed | Active | Draft |
| `record-decision` | Docs keeper | Expensive-to-reverse choice | Active | Draft |
| `prepare-release` | Release | Verified change ready to ship | Active | Draft |
| `handoff` | Any | Task moves between roles | Active | Draft |

Statuses are stated **per stack**, `Planned` → `Draft` → `Active`, because proof
is per stack: a skill is `Active` only where it has been run successfully at
least once, and an untested skill is an assertion. The Node column is proven by
the first project's dry run (`docs/decisions/0005`). Python has no such run, so
every skill is `Draft` there even though its file is unchanged; the commands are
in [`stacks/python.md`](./stacks/python.md). A skill that turns out to be
stack-independent still needs one Python run before its Python cell says
`Active`.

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

| Note | Stack | Status |
| --- | --- | --- |
| [`stacks/node.md`](./stacks/node.md) | TypeScript on Node with Vitest | Active |
| [`stacks/python.md`](./stacks/python.md) | Python: ruff, mypy, pytest, pip-licenses | Draft |

A note is `Draft` until a project on that stack has run its commands end to end.
`stacks/` is documentation, not a skill, so `check-docs.sh`'s catalog check does
not require an entry here for it (`scripts/check-docs.sh` iterates
`agents/skills/*.md` only).

## Template

```markdown
<!-- crew-skill
owner: <role from agents/roles/, or any>
stacks: <stack notes that apply, or any>
-->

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
