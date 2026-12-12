# Agent Guild

*Your software crew, from build to launch.*

Agent Guild is a crew of AI coding agents you hire into a project you already
own. It is not an application and not a copy-me template: you pin it as an
`agent-guild/` git submodule, run one installer, and the project gains a written
contract, enforceable guardrails, staffed roles, and a skills library the team
pulls in as needed.

```bash
cd my-project
git submodule add <repo-url> agent-guild
bash agent-guild/scripts/hire.sh        # writes guild.conf, scripts/verify.sh, AGENTS.md
bash scripts/verify.sh                  # 0 means the crew found the host, its config and its checks
```

Read the host scaffold [`AGENTS.host.md`](./agents/templates/AGENTS.host.md) —
`hire.sh` writes it as `AGENTS.md`, the only contract an agent loads in your
project — and [`docs/hiring.md`](./docs/hiring.md) for what you get, what you
own, and how to move the pin. This repository's own
maintenance contract is [`CREW.md`](./CREW.md); it ships no `AGENTS.md`, so a crew
checkout can never override yours.

## What's in the box

| Path | Purpose |
| --- | --- |
| `CREW.md` | The crew's own contract: layout, roles, boundaries, definition of done |
| `docs/guardrails.md` | What agents may and may not do, and how each rule is enforced |
| `docs/ci-contract.md` | Provider-neutral pipeline contract; the crew ships no CI config |
| `docs/architecture.md` | How the crew is put together — never a host's stack |
| `docs/conventions.md` | Naming, commits, testing, review |
| `docs/crew-config.md` | The host roster schema: keys, format, overlay and validation |
| `docs/context-budget.md` | What each role loads before it starts, and the ceiling on it |
| `docs/hiring.md` | What you get, how to pin it, what you own, how to upgrade, what to read |
| `docs/contributing.md` | Reporting a crew bug without editing the crew, and contributing upstream |
| `docs/compatibility.md` | Version policy: what a minor may change, and what a mismatch means |
| `docs/harness-interop.md` | How each harness loads the contract, passes the brief and counts turns |
| `docs/releasing.md` | The pre-tag gate, tag rules and the post-tag smoke test |
| `docs/meet-the-team.md` | The roster in plain language: a portrait, one paragraph and one handoff per role |
| `docs/decisions/` | Decision records with context and consequences |
| `agents/roles/` | The team: mission, allowed scope, handoff artifact, hiring bar |
| `agents/skills/` | Reusable procedures, loaded on demand |
| `agents/templates/` | Host scaffolding the installer writes: `AGENTS.host.md` (your contract) and `verify.host.sh` (your wrapper) |
| `agents/prompts/` | Ready-to-hand task prompts |
| `agents/workflows/` | Multi-role sequences with human checkpoints |
| `scripts/` | `hire.sh`, `verify.sh`, and the checks: self-test, docs, crew config, crew pin, handoff, hooks, diff scope, licenses |
| `docs/template-history/` | Crew-internal build record; a host never needs it |
| `CHANGELOG.md`, `.template-version` | Host-facing changes, and the crew-internal version file `crew_version` must match |
| `LICENSE` | MIT |

## What this is not

Stated plainly, because each of these gets assumed:

- **Not an application.** No product code, no domain model, no features. The crew
  ships no `src/` or `tests/`: those belong to the host, and `verify.sh` discovers
  them where the host keeps them.
- **Not a stack choice.** No runtime, framework, datastore or build tool is
  vendored, and none is recommended by default. `decisions/0005` records the first
  host's answer, not the crew's.
- **Not your pipeline.** No `.github/`, `.gitlab-ci.yml`, `Jenkinsfile` or
  equivalent. The host owns its pipeline; any pipeline is checkout plus
  `bash ./scripts/verify.sh` in the host, on whatever forge you already use.
- **Not a code generator.** `scripts/hire.sh` writes the host-owned files once
  and stops — `guild.conf` and `scripts/verify.sh` only when absent, `AGENTS.md`
  from the scaffold or as an appended block — with no product code, no
  dependencies and no commit.
- **Not autonomy.** Deploy, push to a shared branch, publish, spend, and
  migrations against real data stay with a human, and nothing here performs them.
- **Not a guarantee of correct code.** It makes agents predictable and
  checkable, not right. Inspector independence only holds if you staff it.

## How the team is structured

```
Captain → Builder → Gauntlet → Inspector → Scout → human gate → Dispatcher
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
the point of the crew: guardrails you can test, not guardrails you hope for.

A green gate is not a proven one. Checks that could not run report `skipped`, and
`verify.sh` prints every skip under `NOT PROVEN:` before its summary: on a fresh
crew checkout that is usually `secrets`, `licenses`, `crew` and `pin`. Set
`REQUIRE_SCANNERS=1` where a skip must fail the build. The crew folder is also checked: `pin` prints
the tag it is on, or the local edits that make it a fork, and `CREW_CLEAN=1`
turns a dirty pin into a failure.

CI is deliberately **provider-agnostic**: the crew commits no workflow file,
because hosts use GitHub Actions, GitLab, Azure DevOps, CodePipeline and others in
roughly equal measure. Any pipeline is just checkout + `bash ./scripts/verify.sh`;
the contract is in [`docs/ci-contract.md`](./docs/ci-contract.md).

## Hire the crew

The crew lives **inside** an existing project as `agent-guild/`, and the host
keeps five small paths of its own, plus one optional overlay: `AGENTS.md` (the
only contract agents load there), `guild.conf` (the roster), a thin
`scripts/verify.sh` wrapper, the pinned `agent-guild/` folder, and `crew-local/`
when you create it. Task scratch — briefs, test reports, review notes — goes in
`agent-guild/.crew/tasks/<task>/`, git-ignored and never committed. Who owns each
path, and what an upgrade does to it, is documented once in
[`docs/hiring.md`](./docs/hiring.md#what-you-own-what-is-vendor-content).

### Pin it (submodule)

```bash
cd my-project
git submodule add <repo-url> agent-guild
git -C agent-guild checkout v0.8.0      # a tag, not a branch: the pin is the version
bash agent-guild/scripts/hire.sh
$EDITOR AGENTS.md                       # rewrite every <project> placeholder
$EDITOR guild.conf                      # the roster is already valid; edit your team
bash scripts/verify.sh
```

Commit `.gitmodules`, the `agent-guild` gitlink, `scripts/verify.sh`,
`AGENTS.md` and `guild.conf` together: a host that records the pointer without the
wrapper and the contract fails its first `verify.sh` run. `hire.sh --dry-run`
prints every file and change and writes nothing.

### Without submodules: a pinned copy

```bash
git clone --depth 1 <repo-url> /tmp/agent-guild
rm -rf /tmp/agent-guild/.git
cp -R /tmp/agent-guild my-project/agent-guild
bash my-project/agent-guild/scripts/hire.sh
```

A copy is ordinary host content. There is no pointer to move, so upgrade by
replacing the folder from a tagged checkout, then follow the changelog entry and
re-run `bash scripts/verify.sh`. Keep your own changes in `crew-local/`.

### Legacy: clone and copy-the-whole-tree

Cloning the repository *inside* the host (`git clone <repo-url> agent-guild`) is
no longer documented: git records an embedded repository, which looks like a
submodule without being one. `0.1.0`'s model — copy the tree into an empty
project — is retired; a host that already did it keeps working, and the changelog
says what moving forward involves. See
[`docs/decisions/0009`](./docs/decisions/0009-hiring-as-a-pinned-crew.md).

### Upgrading

Moving the pin **is** the upgrade:

```bash
VERSION=vX.Y.Z                          # the tag you are moving to
git -C agent-guild fetch --tags
git -C agent-guild checkout "$VERSION"
$EDITOR guild.conf                      # set crew_version to the same version
bash scripts/verify.sh
```

Read [`CHANGELOG.md`](./CHANGELOG.md) for what the new version expects of
host-owned files. `crew_version` must equal the crew folder's `.template-version`
(a crew-internal name that is kept for compatibility); a mismatch is a failing
`crew` check, not a warning. Policy: [`docs/compatibility.md`](./docs/compatibility.md).

### After the crew is in place

1. Keep project facts in your own `docs/`, never in the crew folder: it is
   vendor content, and a local edit is lost on the next pin move.
2. Add format/lint/typecheck/test commands to your own tooling, then set
   `REQUIRE_TOOLING=1` in the pipeline so a green build cannot mean "nothing
   ran". A toolchain the crew does not discover goes in `scripts/verify.d/` as a
   name-ordered `*.sh` with the same 0/3/failure contract — never by editing the
   wrapper. `--list` shows what the crew discovered.
3. Optionally install the pre-commit hook into the host, so `verify.sh` runs
   before every commit: `PROJECT_ROOT="$PWD" bash
   agent-guild/scripts/install-hooks.sh` (`--force` replaces an existing hook).
   Nothing is installed automatically, and `git commit --no-verify` bypasses it.
4. Do not prune the crew folder by hand. `docs/template-history/` is
   crew-internal history; leave it in place. The folder is vendor content, so
   the pin owns it: a local prune is lost, or conflicts, on the next pin move.

## Status

The crew is complete enough to hire: contract, guardrails, staffed roles, skills
library and the one-shot installer, validated by end-to-end dry runs recorded in
`docs/template-history/validation.md` (crew-internal history). Strict mode, the
opt-in pre-commit hook, diff scope, secret scanning, the license allow-list, the
roster check and the crew's own self-tests are wired into `scripts/verify.sh`.

`0.4.0` was the first release: the hire direction
([`docs/decisions/0009`](./docs/decisions/0009-hiring-as-a-pinned-crew.md)),
`scripts/hire.sh`, the call-sign roles and this page's hiring story. `0.5.0` adds
the checks that close the core gaps: `pin` reports a dirty or untagged crew
folder, `verify.d/` lets a host register its own checks, the verdict names every
skip under `NOT PROVEN:`, `scripts/check-handoff.sh` proves a report's slots,
optional `model.all` / `model.<role>` labels, and task artifacts live in
`agent-guild/.crew/tasks/<task>/`. `0.6.0` adds the host-facing pages: harness
interop, the measured context budget, and the release checklist. `0.7.0` adds
`scout`, the user acceptance tester who runs the last hands-on check as a
first-time user before the human gate. `0.8.0` is the documentation release: the
pin command, upgrade notes, skip counts and Scout's handoff now match the
checks. A release is a dated `CHANGELOG.md` entry with upgrade notes, a bumped
`.template-version`, and a green `verify.sh` + `selftest.sh` on the exact commit;
the procedure is [`docs/releasing.md`](./docs/releasing.md). The human owner
creates the annotated tag on that commit and a tag is never moved. Pin a tag,
never a branch: the tag is the version.

The skills library has been proven on **one stack only**: TypeScript on Node with
Vitest (`docs/decisions/0005`).
[`agents/skills/stacks/python.md`](./agents/skills/stacks/python.md) documents the
Python commands `verify.sh` already discovers — `ruff check .`, `mypy .`,
`pytest -q`, plus `pip-licenses --format=json` for the license gate — but no
skill has been run against a Python project, so the catalog marks every skill
`Draft` for that stack rather than claiming a second proof.
