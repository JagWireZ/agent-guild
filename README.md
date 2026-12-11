# Agent Guild

*Your software crew, from build to launch.*

A copy-me template for working with a team of AI coding agents. Not an
application: it is the scaffolding that makes agents predictable — a written
contract, enforceable guardrails, staffed roles, and a skills library they pull in
as needed.

```bash
git clone <this> my-project && cd my-project
./scripts/verify.sh        # the only guaranteed command; passes on a fresh copy
```

Then read [CREW.md](./CREW.md) — this repository's maintenance contract. A project
adopted from it keeps its own `AGENTS.md` at its root, written from
[`agents/templates/AGENTS.host.md`](./agents/templates/AGENTS.host.md); the crew
ships no competing `AGENTS.md`, so the host's contract always wins.

## What's in the box

| Path | Purpose |
| --- | --- |
| `CREW.md` | The crew's own contract: layout, roles, boundaries, definition of done |
| `docs/guardrails.md` | What agents may and may not do, and how each rule is enforced |
| `docs/ci-contract.md` | Provider-neutral pipeline contract; no CI config is vendored |
| `docs/architecture.md` | Stack and component map (blank until a stack is chosen) |
| `docs/conventions.md` | Naming, commits, testing, review |
| `docs/meet-the-team.md` | The roster in plain language: a portrait, one paragraph and one handoff per role |
| `docs/decisions/` | Decision records with context and consequences |
| `agents/roles/` | The team: mission, allowed scope, handoff artifact, hiring bar |
| `agents/skills/` | Reusable procedures, loaded on demand |
| `agents/templates/` | Files a host copies once: `AGENTS.host.md` (its contract) and `verify.host.sh` (its wrapper) |
| `agents/prompts/` | Ready-to-hand task prompts |
| `agents/workflows/` | Multi-role sequences with human checkpoints |
| `docs/crew-config.md` | The host roster schema: keys, format, overlay and validation |
| `src/`, `tests/` | Code and tests, empty by design |
| `scripts/` | `verify.sh` plus self-test, docs check, crew-config check, opt-in hook, diff-scope, and license checks |
| `docs/template-history/` | How the template was built; one directory an adopter can delete |
| `CHANGELOG.md`, `.template-version` | Adopter-facing changes and the version a copy came from |
| `LICENSE` | MIT |

## What this is not

Stated plainly, because each of these gets assumed:

- **Not an application.** No product code, no domain model, no features. `src/`
  and `tests/` are empty on purpose; the value is the contract around them.
- **Not a stack choice.** No runtime, framework, datastore or build tool is
  vendored, and none is recommended by default. `decisions/0005` records
  TypeScript on Node with Vitest as one first project's answer, not this
  template's.
- **Not a CI provider's template.** No `.github/`, `.gitlab-ci.yml`,
  `Jenkinsfile` or equivalent. A pipeline is checkout plus
  `bash ./scripts/verify.sh`, on whatever host you already use.
- **Not a scaffolder or CLI.** Nothing to install and no command to run: you
  copy the tree, or pin it as a submodule and move the pin to upgrade
  (`decisions/0006`, `decisions/0007`).
- **Not autonomy.** Deploy, push to a shared branch, publish, spend, and
  migrations against real data stay with a human, and nothing here performs
  them.
- **Not a guarantee of correct code.** It makes agents predictable and
  checkable, not right. Inspector independence only holds if you staff it.

## How the team is structured

```
Captain → Builder → Gauntlet → Inspector → human gate → Dispatcher
```

Roles are staffed, not assumed. The catalog in [`agents/roles/`](./agents/roles/)
states for each role what it owns, what it must not touch, and the artifact it
hands over. The inspector is never the author. Skills are opt-in and named
explicitly in the agent's final report. For a plain-language tour with a portrait
per role, see [`docs/meet-the-team.md`](./docs/meet-the-team.md).

## Guardrails

Three levels, defined in [`docs/guardrails.md`](./docs/guardrails.md):

1. **Enforced** — a script fails the build (e.g. `scripts/verify.sh`).
2. **Documented** — written in `CREW.md` and `docs/guardrails.md`, requires
   human review to break.
3. **Advisory** — guidance; not mechanically checked, and labeled as such.

Nothing is described as "enforced" unless a command proves it. This distinction is
the point of the template: guardrails you can test, not guardrails you hope for.

CI is deliberately **provider-agnostic**: the template commits no workflow file,
because adopters use GitHub Actions, GitLab, Azure DevOps, CodePipeline and
others in roughly equal measure. Any pipeline is just checkout + `bash
./scripts/verify.sh`; the contract is in [`docs/ci-contract.md`](./docs/ci-contract.md).

## Adopt as a subfolder

The crew is built to live **inside** an existing project as `agent-guild/`,
with the identical layout whether it arrives by submodule, clone or plain copy
(`docs/decisions/0007`). A host keeps four things of its own, plus one optional
overlay:

| Host path | Where it comes from |
| --- | --- |
| `AGENTS.md` | copied from [`agents/templates/AGENTS.host.md`](./agents/templates/AGENTS.host.md) and rewritten for the project; the only contract agents load there |
| `guild.conf` | written from the schema in [`docs/crew-config.md`](./docs/crew-config.md); the roster, not project facts |
| `scripts/verify.sh` | copied from [`agents/templates/verify.host.sh`](./agents/templates/verify.host.sh); sets `PROJECT_ROOT` and runs the crew's verify |
| `agent-guild/` | this repository, by one of the three forms below |
| `crew-local/` | optional overlay for project roles, skills and stack notes, at crew-relative paths; a name in both resolves to the overlay |

### Submodule (recommended)

```bash
cd my-project
git -c protocol.file.allow=always submodule add <this-repo-url> agent-guild
mkdir -p scripts
cp agent-guild/agents/templates/verify.host.sh scripts/verify.sh
cp agent-guild/agents/templates/AGENTS.host.md AGENTS.md
$EDITOR AGENTS.md             # replace every <project>
$EDITOR guild.conf            # write the roster; docs/crew-config.md has the schema
bash scripts/verify.sh        # 0 means the crew found the host, its config and its checks
```

Commit `.gitmodules`, the `agent-guild` gitlink, `scripts/verify.sh`,
`AGENTS.md` and `guild.conf` together: a host that records the pointer
without the wrapper and the contract fails its first `verify.sh` run.

### Clone

```bash
git clone <this-repo-url> agent-guild
```

Then copy the wrapper and contract exactly as above. Git records a clone inside
the host as an embedded repository, which behaves like a submodule pointer; update
it with `git -C agent-guild pull` and commit the new pointer.

### Plain copy

```bash
cp -R <path-to-agent-guild> agent-guild && rm -rf agent-guild/.git
```

Then copy the wrapper and contract. A copy is ordinary host content: there is no
pointer to move and no clean way to separate a local edit from an upgrade, so
re-copy from a tag instead of diffing by hand, and keep your own changes in
`crew-local/`.

### Upgrading

Pin the crew to a tag — `git -C agent-guild checkout v0.3.0`, then commit the
new pointer. **Changing the pin is the upgrade** for submodule and clone
adopters; read [`CHANGELOG.md`](./CHANGELOG.md) for what the new version expects,
set `crew_version` in `guild.conf` to match the crew folder's
`.template-version`, and re-run `bash scripts/verify.sh`. A mismatch between the
two is a failing `crew` check, not a warning.

### After the crew is in place

1. Keep project facts in your own `docs/`, never in the crew folder: it is
   vendor content, and a local edit is lost on the next pin move.
2. Add format/lint/typecheck/test commands to your own tooling, then set
   `REQUIRE_TOOLING=1` in the pipeline so a green build cannot mean "nothing
   ran". `--list` shows what the crew discovered.
3. Optionally install the pre-commit hook into the host, so `verify.sh` runs
   before every commit: `PROJECT_ROOT="$PWD" bash
   agent-guild/scripts/install-hooks.sh` (`--force` replaces an existing
   hook). Nothing is installed automatically, and `git commit --no-verify`
   bypasses it.
4. A plain-copy adopter can delete `agent-guild/docs/template-history/`;
   submodule and clone adopters leave the crew exactly as shipped so the next
   pin move stays clean. Nothing in the live tree links to that directory.

## Status

Foundation, guardrails and the skills library, validated by an end-to-end dry
run (recorded in `docs/template-history/validation.md`). Strict mode, the opt-in
pre-commit hook, diff scope, secret scanning, the license allow-list, the roster
check and the repository's own self-tests are wired into `scripts/verify.sh`.
`0.3.0` renames the project to **Agent Guild**, its crew folder to `agent-guild/`
and the host roster to `guild.conf`; the subfolder delivery from `0.2.0`
(`docs/decisions/0007`) is otherwise unchanged and ready to publish. Creating the
tag is the human release gate, and no tag is created here.

The skills library has been proven on **one stack only**: TypeScript on Node with
Vitest (`docs/decisions/0005`).
[`agents/skills/stacks/python.md`](./agents/skills/stacks/python.md) documents the
Python commands `verify.sh` already discovers — `ruff check .`, `mypy .`,
`pytest -q`, plus `pip-licenses --format=json` for the license gate — but no
skill has been run against a Python project, so the catalog marks every skill
`Draft` for that stack rather than claiming a second proof.
