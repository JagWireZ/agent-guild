# The crew config: `guild.conf`

A host that hires the crew keeps one small file at its root, `guild.conf`.
`scripts/hire.sh` writes it once from the default roster below; the host then
edits its own copy and the installer never overwrites it. It defines **the agent
team only**: which roles are staffed, which skills each role may use, which stack
notes apply, and the run limits. It holds no project facts, no secrets, no URLs
and no paths outside the project — those belong in the host's own `docs/`. The
decisions behind it are [0007](./decisions/0007-crew-as-subfolder.md) and
[0009](./decisions/0009-hiring-as-a-pinned-crew.md).

`scripts/check-crew.sh` validates the file, and `scripts/verify.sh` runs it as
the `crew` check. A host with no config gets exit `3` from that check, which
`verify.sh` counts as **skipped** — never as a pass.

## Example

```ini
# guild.conf: the agent team only. No project facts.
crew_version=0.8.0
crew_dir=agent-guild
overlay_dir=crew-local

roles=captain builder gauntlet inspector sentinel scribe scout dispatcher

skills.all=handoff
skills.captain=choose-stack
skills.builder=add-feature fix-bug wire-verify
skills.gauntlet=add-test fix-bug
skills.inspector=review-diff
skills.sentinel=audit-dependencies
skills.scribe=record-decision
skills.dispatcher=prepare-release

stack_notes=node

# Optional: the top-level paths this project requires. Unset, an unlisted
# top-level folder is a notice; set, every folder must be listed here.
# layout=src tests docs

max_attempts=3
max_turns=40

# Optional model labels: one word per role, a label for the harness, not a
# setting the crew can apply. `model.all` covers every role that has no line.
# model.all=sonnet
# model.builder=haiku
```

Every skill listed here names the role above it (or `any`) in its own header. A
skill listed under the wrong role fails the `crew` check, naming the line —
which is the rule working, not a wording choice.

## Keys

| Key | Meaning | Validation |
| --- | --- | --- |
| `crew_version` | The crew version this project pinned | Required; must equal the crew folder's version file `.template-version` (a crew-internal name the installer fills in for you) |
| `crew_dir` | The delivered crew folder, relative to the project root | Defaults to `agent-guild`; the folder must exist |
| `overlay_dir` | The optional project overlay | Defaults to `crew-local`; need not exist |
| `roles` | Enabled roles, space-separated | Required; each needs `agents/roles/<role>.md` in the crew or the overlay |
| `skills.<role>` | Skills that role may use | Each must exist in `agents/skills/` or the overlay, and its header must name that role or `any` |
| `skills.all` | Skills every enabled role may use | Same existence and header check; no owner match required |
| `stack_notes` | Stack notes to load from `agents/skills/stacks/` | Each needs `agents/skills/stacks/<name>.md` in the crew or the overlay |
| `layout` | Optional: the top-level paths this project requires, space-separated | Each entry must be a relative word (no URL, no leading `/`, no `..`); a trailing slash is ignored. Listed paths must exist, and every top-level folder must be listed. Unset, an unlisted top-level folder is a notice, not a failure |
| `model.all` | Optional: the model label every role runs on by default | One word; never validated as a model name |
| `model.<role>` | Optional: the model label for one enabled role | One word; `<role>` must be in `roles` |
| `max_attempts` | Attempts per failing check | A number no greater than 3 |
| `max_turns` | Agent turns per task | A number no greater than 40 |

`roles` and `crew_version` are required: a file that sets neither describes no
team and pins no crew, so it cannot be validated.

`model.all` and `model.<role>` are **labels, not settings**: the crew cannot set
a harness's model, so the value is free text that the Captain copies into the
task brief's Model column. The validator checks only that it is one word and that
`<role>` is enabled; it never guesses whether a model name exists. The keys are
optional and the installer writes them commented out, so the default roster still
parses.

The role floor is checked here, not by prose: `builder` without `inspector`
fails the `crew` check. The Inspector is still never the author of the change
under review — no command proves author identity, so that half stays
`Documented` (`docs/guardrails.md` §7).

## Format and parser rules

- One `key=value` per line. `#` starts a comment and must be on its own line;
  blank lines are ignored.
- Values are space-separated words. `crew_version`, `crew_dir`, `overlay_dir`,
  `model.all`, `model.<role>`, `max_attempts` and `max_turns` take exactly one
  word; `roles`, `skills.<role>`, `skills.all`, `stack_notes` and `layout` take
  lists.
- An unknown key, a duplicate key, or a line that is neither a comment nor
  `key=value` fails, naming the line — a typo cannot silently disable a check.
- A value may not contain a URL (`://`), start with `/`, or contain a `..`
  segment: the file describes a team, not a location. Secrets are refused the
  same way as anywhere else in the repository (`docs/guardrails.md` §3).
- The same name in `overlay_dir` and `crew_dir` resolves to the overlay, so a
  project can replace a role, skill or stack note without editing the crew.
- The format is read by bash and by `node` with no new dependency
  ([0003](./decisions/0003-dependency-and-license-policy.md)).

## Skill headers

Every file in `agents/skills/*.md` opens with a machine-readable block, so the
validator never parses prose:

```markdown
<!-- crew-skill
owner: builder gauntlet
stacks: any
-->
```

- `owner:` — one or more role names from `agents/roles/`, space-separated, or
  `any`. A role may only be configured with a skill that names it or says `any`.
- `stacks:` — stack notes that apply, or `any`.

A listed skill with no block, an empty or malformed `owner:`/`stacks:` line, or
an owner that names neither the configured role nor `any` fails the `crew`
check. The human catalog stays in `agents/skills/README.md`; the header is the
part a script reads.

## Overlay

`crew-local/` (or whatever `overlay_dir` names) mirrors the crew's relative
paths: `agents/roles/<role>.md`, `agents/skills/<skill>.md`,
`agents/skills/stacks/<name>.md`. It is optional, it is never required to exist,
and it is never edited *into* the crew folder — that keeps the pin clean enough
for a submodule upgrade to be a version move.

`<crew_dir>/.crew/` is not config and not part of the overlay: it is git-ignored
task scratch (briefs, test reports, review notes), never read by this validator
and never committed.

## Exit status and enforcement

| Status | Meaning |
| --- | --- |
| `0` | The config is valid against this crew and overlay |
| `1` | At least one problem; every message names `guild.conf:<line>` and quotes the line |
| `3` | No config at all: reported `skipped` by `verify.sh`, never passed |

`PROJECT_ROOT` decides which config is validated, so a host wrapper validates the
host's roster while the crew's own checks still run against the crew repository.
Run it alone with `./scripts/check-crew.sh`, or through the gate with
`./scripts/verify.sh --only crew`.

`./scripts/check-crew.sh --print <key>` prints one effective value — `crew_dir`,
`overlay_dir`, `layout`, `roles` and the rest — and exits `0`, or exits `3` with
no config. `check-docs.sh` and the host wrapper read the config this way, so the
file is parsed in exactly one place. An unknown key is exit `2`.
