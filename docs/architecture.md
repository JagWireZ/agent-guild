# Architecture

Two things live under this name, kept separate on purpose:

1. **The template** — this repository, **Agents on Deck**: a scaffolding kit for
   hiring an agentic team. Stable, generic, no product code.
2. **The product** — whatever a project built from the template becomes. That
   section is blank until a stack is chosen.

## The template

Three layers, each with a job:

| Layer | Files | Job |
| --- | --- | --- |
| Contract | `CREW.md`, `agents/templates/AGENTS.host.md`, `agents/roles/` | Say who may do what, and when work is done |
| Guardrails | `docs/guardrails.md`, `scripts/verify.sh`, `.gitignore` | Stop the wrong thing from landing |
| Knowledge | `docs/`, `agents/skills/`, `agents/prompts/` | Preserve context across agents and sessions |

Design rules for the template itself:

- **One source of truth per rule.** A boundary lives in `CREW.md` (mirrored by the
  host template's copy for adopters), its enforcement in `docs/guardrails.md`;
  nowhere else. Duplicated rules drift.
- **Enforcement is a command or it is a label.** Never call something "enforced"
  without a check that fails.
- **Every path is documented.** A directory an agent cannot find is a directory
  it will reinvent.
- **Skills are opt-in.** Loading everything wastes context; the agent pulls the
  skill named for the task and reports which one it used.
- **No product opinions.** No bundled framework, no pre-committed database. The
  template must be adoptable by a Python API or a Rust CLI without deletion work.
- **No platform opinions.** No CI provider, no hosting config, no issue-template
  conventions. Integrations are adapters described by a contract
  (`docs/ci-contract.md`) and written in the instantiated project.

## Invariants

- `./scripts/verify.sh` exits 0 on a fresh clone with no setup.
- The reviewer is never the author of the change under review.
- No rule is listed with a level stronger than its enforcement.
- Documentation references resolve: `scripts/check-docs.sh` fails on a broken
  relative link, an unlisted ADR, role or skill, or a stale checklist reference.
- The checks have regression tests: `scripts/selftest.sh` proves each enforcement
  claim by making it fail first.
- Deleting content never requires reading chat history to know what was lost.
- A pipeline needs only checkout + `bash ./scripts/verify.sh`; no provider file
  exists in the template to drift or to conflict with the adopter's choice.

## The product

Status: **not yet designed.**

### Overview

_What the system does, in two or three sentences._

### Stack

| Concern | Choice | Notes |
| --- | --- | --- |
| Language | _TBD_ | |
| Runtime | _TBD_ | |
| Datastore | _TBD_ | |
| Test runner | _TBD_ | |

### Components

_One bullet per module under `src/`: what it owns, and what it must not reach into._

### Data flow

_How a request or unit of work moves through the system._
