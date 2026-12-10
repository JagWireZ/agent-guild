# Agents on Deck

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
| `docs/decisions/` | Decision records with context and consequences |
| `agents/roles/` | The team: mission, allowed scope, handoff artifact, hiring bar |
| `agents/skills/` | Reusable procedures, loaded on demand |
| `agents/templates/` | Files a host copies once: `AGENTS.host.md` (its contract) and `verify.host.sh` (its wrapper) |
| `agents/prompts/` | Ready-to-hand task prompts |
| `agents/workflows/` | Multi-role sequences with human checkpoints |
| `src/`, `tests/` | Code and tests, empty by design |
| `scripts/` | `verify.sh` plus self-test, docs check, opt-in hook, diff-scope, and license checks |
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
- **Not a scaffolder or CLI.** Nothing to install, no version to upgrade in
  place: you copy the tree (`decisions/0006`).
- **Not autonomy.** Deploy, push to a shared branch, publish, spend, and
  migrations against real data stay with a human, and nothing here performs
  them.
- **Not a guarantee of correct code.** It makes agents predictable and
  checkable, not right. Reviewer independence only holds if you staff it.

## How the team is structured

```
Orchestrator → Implementer → Tester → Reviewer → human gate → Release
```

Roles are staffed, not assumed. The catalog in [`agents/roles/`](./agents/roles/)
states for each role what it owns, what it must not touch, and the artifact it
hands over. The reviewer is never the author. Skills are opt-in and named
explicitly in the agent's final report.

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

## Adopting this template for a real project

1. Copy the tree. `CREW.md` is the crew's own contract, not your project's:
   write your root `AGENTS.md` from `agents/templates/AGENTS.host.md` and keep it
   at the root, where it is the only contract agents load.
2. Pick a stack; update **Stack**, **Commands**, `docs/architecture.md`.
3. Add format/lint/typecheck/test commands and wire them into `scripts/verify.sh`,
   then set `REQUIRE_TOOLING=1` in the pipeline so a green build cannot mean
   "nothing ran".
4. Optionally install the pre-commit hook so `verify.sh` runs before every
   commit: `./scripts/install-hooks.sh` (`--force` replaces an existing hook).
   Nothing is installed automatically, and `git commit --no-verify` bypasses it.
5. Delete `docs/template-history/` and the placeholder `README`s in `src/` and
   `tests/` once real code exists; the history is how this template was built,
   not work an adopter inherits.
6. Leave [`docs/template-history/`](./docs/template-history/) alone at first. It
   holds how this template was built, including the retired decision log; an
   adopter who does not want it deletes the directory in one step. Nothing in
   the live tree links to it.

## Status

Foundation, guardrails and the skills library, validated by an end-to-end dry
run (recorded in `docs/template-history/validation.md`). Strict mode, the opt-in
pre-commit hook, diff scope, secret scanning, the license allow-list and the
repository's own self-tests are wired into `scripts/verify.sh`. `0.1.0` is ready
to publish; creating the tag is the human release gate.
