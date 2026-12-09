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

Then read [AGENTS.md](./AGENTS.md) — that is the file every agent loads first.

## What's in the box

| Path | Purpose |
| --- | --- |
| `AGENTS.md` | The contract: layout, roles, boundaries, definition of done |
| `docs/guardrails.md` | What agents may and may not do, and how each rule is enforced |
| `docs/ci-contract.md` | Provider-neutral pipeline contract; no CI config is vendored |
| `docs/architecture.md` | Stack and component map (blank until a stack is chosen) |
| `docs/conventions.md` | Naming, commits, testing, review |
| `docs/decisions/` | Decision records with context and consequences |
| `agents/roles/` | The team: mission, allowed scope, handoff artifact, hiring bar |
| `agents/skills/` | Reusable procedures, loaded on demand |
| `agents/prompts/` | Ready-to-hand task prompts |
| `agents/workflows/` | Multi-role sequences with human checkpoints |
| `src/`, `tests/` | Code and tests, empty by design |
| `scripts/` | `verify.sh` plus opt-in hook, diff-scope, and license checks |
| `TEMP-CHECKLIST.md` | **Temporary** readiness checklist; delete once complete |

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
2. **Documented** — written in `AGENTS.md`, requires human review to break.
3. **Advisory** — guidance; not mechanically checked, and labeled as such.

Nothing is described as "enforced" unless a command proves it. This distinction is
the point of the template: guardrails you can test, not guardrails you hope for.

CI is deliberately **provider-agnostic**: the template commits no workflow file,
because adopters use GitHub Actions, GitLab, Azure DevOps, CodePipeline and
others in roughly equal measure. Any pipeline is just checkout + `bash
./scripts/verify.sh`; the contract is in [`docs/ci-contract.md`](./docs/ci-contract.md).

## Adopting this template for a real project

1. Copy the tree, keep `AGENTS.md` at the root.
2. Pick a stack; update **Stack**, **Commands**, `docs/architecture.md`.
3. Add format/lint/typecheck/test commands and wire them into `scripts/verify.sh`,
   then set `REQUIRE_TOOLING=1` in the pipeline so a green build cannot mean
   "nothing ran".
4. Optionally install the pre-commit hook so `verify.sh` runs before every
   commit: `./scripts/install-hooks.sh` (`--force` replaces an existing hook).
   Nothing is installed automatically, and `git commit --no-verify` bypasses it.
5. Delete the template-only docs you do not need, and the placeholder `README`s
   in `src/` and `tests/` once real code exists.
6. Work through [`TEMP-CHECKLIST.md`](./TEMP-CHECKLIST.md), then delete it.

## Status

Foundation and guardrail automation. Strict mode, the opt-in pre-commit hook,
diff scope, secret scanning, and the license allow-list are wired into
`scripts/verify.sh`; the skills library and the remaining checklist items are
still being built out.
