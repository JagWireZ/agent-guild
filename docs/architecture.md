# Architecture

Agent Guild is a library, not a product: a crew of agent roles, a written
contract, guardrails, and the scripts that enforce them. A host hires it as a
pinned `agent-guild/` folder and upgrades by moving the pin
([0009](./decisions/0009-hiring-as-a-pinned-crew.md)). Nothing here describes any
host's stack; each host owns its own `docs/architecture.md`.

## The crew

Three layers, each with a job:

| Layer | Files | Job |
| --- | --- | --- |
| Contract | `CREW.md`, `agents/templates/AGENTS.host.md`, `agents/roles/` | Say who may do what, and when work is done |
| Guardrails | `docs/guardrails.md`, `scripts/verify.sh`, `scripts/verify.d/`, `.gitignore` | Stop the wrong thing from landing |
| Knowledge | `docs/`, `agents/skills/`, `agents/prompts/` | Preserve context across agents and sessions |

Design rules for the crew itself:

- **One source of truth per rule.** A boundary lives in `CREW.md` (mirrored by the
  host scaffold for hosts), its enforcement in `docs/guardrails.md`; nowhere
  else. Duplicated rules drift.
- **Enforcement is a command or it is a label.** Never call something "enforced"
  without a check that fails.
- **Every path is documented.** A directory an agent cannot find is a directory
  it will reinvent.
- **Skills are opt-in.** Loading everything wastes context; the agent pulls the
  skill named for the task and reports which one it used.
- **No product opinions.** No bundled framework, no pre-committed database. The
  crew must fit a Python API or a Rust CLI without deletion work, and it ships no
  `src/` or `tests/` of its own.
- **No platform opinions.** No CI provider, no hosting config, no issue-template
  conventions. Integrations are adapters described by a contract
  (`docs/ci-contract.md`) and written in the host project.
- **Host-owned files are written once.** `scripts/hire.sh` writes `guild.conf`
  and `scripts/verify.sh` only when they are absent, writes `AGENTS.md` when it is
  absent and appends a marked block otherwise; it never creates the optional
  overlay and has no upgrade duty.

## How a host carries the crew

```
my-project/
├── AGENTS.md            # thin host contract: names the crew, the config, verify
├── guild.conf           # the roster: roles, skills per role, stack notes, limits
├── scripts/
│   └── verify.sh        # thin wrapper: set PROJECT_ROOT, exec the crew's verify
├── crew-local/          # optional overlay: project-specific roles and skills
└── agent-guild/         # the crew: agents/, docs/, scripts/ — vendor content
```

- `agent-guild/` is the pinned crew. An edit to a tracked file there is replaced
  on the next pin move, so a project-specific role or skill goes in the overlay.
- `scripts/verify.sh` is the host wrapper. It resolves the host root, exports
  `PROJECT_ROOT=host` and `CREW_MODE=host`, and execs
  `agent-guild/scripts/verify.sh`. Every pipeline and every agent runs the
  wrapper, never the crew's copy directly.
- `guild.conf` selects the roster. `crew-local/` extends it; the crew folder is
  not the place for a host-specific role or skill. Schema and precedence:
  `docs/crew-config.md`.
- `scripts/verify.d/*.sh` is the extension point: the host's own checks, run in
  name order as `verify.d/<name>` with the same 0/3/failure contract, so an
  unlisted toolchain never means editing the wrapper.
- `agent-guild/.crew/tasks/<task>/` holds the task's brief, test report and
  review notes. It is scratch and git-ignored, inside the vendor folder but not
  part of it: no committed file, and nothing a pin move replaces.
- The full host story — what to read, what you own, upgrade and support — is
  `docs/hiring.md`, which holds the canonical table of who owns which path.

## Invariants

- `./scripts/verify.sh` exits 0 on a fresh crew clone with no setup.
- A host's `scripts/verify.sh` is the wrapper; running the crew's copy directly
  from a host root reports a missing roster and no project checks.
- The inspector is never the author of the change under review.
- No rule is listed with a level stronger than its enforcement.
- Documentation references resolve: `scripts/check-docs.sh` fails on a broken
  relative link, an unlisted ADR, role or skill, or a stale checklist reference.
- The checks have regression tests: `scripts/selftest.sh` proves each enforcement
  claim by making it fail first.
- Deleting content never requires reading chat history to know what was lost.
- A pipeline needs only checkout + `bash ./scripts/verify.sh`; no provider file
  exists in the crew to drift or to conflict with the host's choice.
