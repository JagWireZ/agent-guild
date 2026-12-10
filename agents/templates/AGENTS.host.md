# AGENTS.md

Template: copy this file to a host project's root as `AGENTS.md` and replace every
`<project>` below. In this repository it is a template only; see `CREW.md` for the
crew's own contract.

This is the contract for any AI agent working in **<project>**, and the only
contract loaded here. Read it first, then `agents-on-deck.conf`, the task brief,
and `docs/guardrails.md`.

The crew — roles, skills, workflows and the check scripts — lives in
`agents-on-deck/`, a pinned copy of Agents on Deck (a git submodule by
preference). It is vendor content: read it, never edit it. Project-specific roles
and skills go in the optional `crew-local/` overlay, at the same relative paths;
a name present in both resolves to the overlay.

## Layout

```
<project>/
├── AGENTS.md              # this contract (start here)
├── agents-on-deck.conf    # the agent team: roles, skills, stack notes, limits
├── scripts/
│   └── verify.sh          # thin wrapper: sets PROJECT_ROOT, runs the crew's verify
└── agents-on-deck/        # the crew: agents/, docs/, scripts/
```

`crew-local/` appears only if you create the overlay. Add your own top-level
directories to this block as they appear: `check-docs.sh` in host mode requires
every top-level path to be listed, and it never requires the optional overlay or
the crew folder to be.

## Commands

Only one command is guaranteed to exist. Run it before claiming work is done:

```bash
./scripts/verify.sh      # runs the checks this project and its crew actually have
```

It runs the crew's checks against this project and discovers the project's own
tooling. Optional checks report `skipped` when they cannot run; a skip is never a
pass. `REQUIRE_TOOLING=1` turns a run with no project check into a failure, and
`--list` / `--only <check>` select checks.

## Working as a team

Agents are staffed by the roles enabled in `agents-on-deck.conf`; the
Orchestrator reads that file, resolves each role's skills and names them in the
task brief. A `reviewer` is required whenever an `implementer` is enabled, and the
Reviewer is never the author of the change under review.

```
Orchestrator → Implementer → Tester → Reviewer → (human gate) → Release
```

Each handoff carries an artifact: plan, diff, test report, or review notes. No
verbal handoffs. Skills are opt-in, not ambient: load the skill named for the
task, and say which one you used in the final message.

## Guardrails (summary)

The registry with enforcement levels is the crew's `agents-on-deck/docs/guardrails.md`.
The config may tighten a limit; loosening one is an explicit, called-out change.
The five human gates and the attempt/turn ceilings are not configurable.

- **Stay in scope.** Change only what the task needs.
- **Stay inside the repository.** No reads or writes outside it unless given an
  exact path.
- **No unrequested expansion.** No new dependencies, services, or infrastructure.
- **No secrets in the repo.** Use `.env` (git-ignored); document keys in
  `.env.example`.
- **No history surgery.** No force-push or commit rewriting without instruction.
- **Never claim a check you did not run.** Report failures and skips plainly.
- **Human gate before irreversible external effects** — deploys, pushes to shared
  branches, publishing, migrations against real data, spend.

## Definition of done

1. The change matches the request — nothing extra was added "while in there".
2. `./scripts/verify.sh` passes, or the failure is reported explicitly.
3. New behavior has a test once a test runner is configured.
4. Guardrails were not weakened silently: a changed guardrail is called out and
   justified in the final message.
5. `docs/` and this file are updated if the layout, commands, roles, or invariants
   changed.
6. The final message states what was checked, what was not, and any assumption made.
