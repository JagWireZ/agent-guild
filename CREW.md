# CREW.md

This is the contract for any AI agent working on **Agent Guild** itself — the
crew, not a project that hires it. It defines the library: the roles, the
guardrails, the skills and the checks a host receives when it pins the crew.
Read this first, then `README.md` and `docs/guardrails.md`.

It is not a host's contract. A project that hires the crew keeps its own
`AGENTS.md` at its root, written by `scripts/hire.sh` from
`agents/templates/AGENTS.host.md`, and that is the only contract an agent loads
there. This repository ships no `AGENTS.md`, so a crew checkout can never
override the host's.

## What this repository is

A library a host hires, not an application. It ships the parts of a working
relationship with AI agents that are expensive to retrofit:

- a written contract (`CREW.md`, plus the host scaffold) with explicit boundaries
  and a definition of done,
- guardrails with named enforcement levels (`docs/guardrails.md`),
- a role catalog so agents are staffed deliberately instead of generically
  (`agents/roles/`),
- a skills library that agents pull in on demand (`agents/skills/`),
- a one-shot installer that writes the host's owned files (`scripts/hire.sh`),
- knowledge that survives context loss (`docs/`), and
- one command every agent must run before saying "done" (`scripts/verify.sh`).

Keep the crew generic. Host facts belong in the host's own `docs/` or in its
`crew-local/` overlay, never in the crew's defaults.

## Scope

The crew is stack-free: no product code, no `src/`, no `tests/`, no build tool.
Each host chooses its own stack and keeps the single source of truth for it in
its own `docs/architecture.md`; this repository's `docs/architecture.md` describes
the library. A change to the crew that only makes sense for one host belongs in
that host's overlay, not here.

## Layout

```
.
├── CREW.md                # this crew's maintenance contract (not a host's)
├── README.md              # human-facing overview and the hire quickstart
├── LICENSE                # MIT
├── CHANGELOG.md           # host-facing changes; what a host does when it moves the pin
├── .template-version      # crew-internal version file; guild.conf's crew_version must match it
├── docs/                  # durable knowledge, not code
│   ├── architecture.md    # how the crew is put together (never a host's stack)
│   ├── conventions.md     # naming, commits, testing, review
│   ├── guardrails.md      # what agents may/may not do, and how it is enforced
│   ├── ci-contract.md     # what any pipeline must do; provider-independent
│   ├── crew-config.md     # the host roster file: keys, format, validation
│   ├── context-budget.md  # what each role loads before it starts, and the ceiling
│   ├── hiring.md          # what a host gets, how to pin it, what it owns, what to read
│   ├── contributing.md    # reporting a crew bug, the overlay rule, contributing upstream
│   ├── compatibility.md   # version policy: what a minor may change, mismatch handling
│   ├── harness-interop.md # how a harness loads the contract, brief and turn count
│   ├── meet-the-team.md   # the roster in plain language, one portrait per role
│   ├── releasing.md       # pre-tag gate, tag rules, post-tag smoke test
│   ├── avatars/           # portraits used by meet-the-team.md
│   ├── decisions/         # one ADR per irreversible or surprising choice
│   └── template-history/  # how this crew was built; crew-internal, hosts do not read it
│       ├── README.md
│       ├── TEMP-CHECKLIST.md       # retired build checklist (was at the root)
│       ├── TEMP-REVIEW-ACTIONS.md  # retired review actions (was at the root)
│       ├── build-skills-library.md
│       ├── make-guardrails-enforced.md
│       └── validation.md
├── agents/                # the agentic team
│   ├── roles/             # who we "hire": mission, scope, handoff, hiring bar
│   ├── prompts/           # self-contained task prompts with done criteria
│   ├── skills/            # reusable procedures, loaded on demand
│   ├── templates/         # host scaffolding the installer writes: AGENTS.host.md, verify.host.sh
│   └── workflows/         # multi-role sequences with human checkpoints
└── scripts/               # crew automation
    ├── verify.sh          # the one command that must pass before "done"
    ├── hire.sh            # one-shot installer: writes the host's files once
    ├── selftest.sh        # regression tests for the checks themselves
    ├── check-docs.sh      # links, ADR index, catalogs, layout, stale refs
    ├── check-crew.sh      # host roster: roles, skills, stack notes, limits
    ├── check-pin.sh       # is the pinned crew clean and on a tag?
    ├── check-handoff.sh   # a handoff report carries the four fixed slots
    ├── install-hooks.sh   # opt-in pre-commit hook -> verify.sh
    ├── check-scope.sh     # opt-in diff-scope check (SCOPE_PATHS)
    └── check-licenses.sh  # dependency license allow-list
```

Every path above exists in this repository; `check-docs.sh` fails if a listed
path is missing or a top-level path is unlisted. A project that hires the crew
keeps a different, smaller root: `AGENTS.md` (installer-written, then rewritten
for the project), `guild.conf`, a thin `scripts/verify.sh` wrapper, the pinned
`agent-guild/` crew, and an optional `crew-local/` overlay. Who owns each path,
and what an upgrade does to it, is documented once in
`docs/hiring.md` § What you own, what is vendor content.

A crew checkout contains no `AGENTS.md`, so the host's root `AGENTS.md` is the
only contract an agent loads. Those host paths are deliberately not entries in
the tree above: this repository does not run as a host, and its layout check
would rightly report them missing.

Placement rules:

- Crew scripting goes in `scripts/`; durable knowledge in `docs/`; agent assets
  in `agents/`. No module grows its own directory until it needs one.
- No product code and no product tests in the crew. `src/` and `tests/` are the
  host's, and `verify.sh` discovers the host's tooling from the host root.
- Anything an agent needs to repeat goes in `agents/skills/`, not in chat.
- A file the installer writes once into a host ships in `agents/templates/`; it is
  host scaffolding, never the crew's own contract or wrapper.
- Anything an agent must never get wrong goes in `docs/guardrails.md` and, where
  possible, into `scripts/verify.sh`.
- Decisions with no cheap reversal go in `docs/decisions/` as
  `NNNN-short-title.md` with Context / Decision / Consequences.
- Every new top-level path gets a line here and in `README.md` in the same change.

## Commands

Only one command is guaranteed to exist. Run it before claiming work is done:

```bash
./scripts/verify.sh      # runs whatever checks the repo actually has
```

It discovers configured tooling (package.json scripts, pyproject, Makefile, Go,
Cargo) and runs the applicable lint / typecheck / test steps, keeping going after
a failure. With nothing configured it says so and exits 0.

**The crew ships no pipeline.** A pipeline belongs to the host: checkout, then
`bash ./scripts/verify.sh` at the host root (the host's wrapper, not the crew's
copy), exit status is the gate. Do not add `.github/`, `.gitlab-ci.yml`,
`azure-pipelines.yml`, `buildspec.yml`, or a `Jenkinsfile` here. Contract:
`docs/ci-contract.md`.

| Task        | Command |
| ----------- | ------- |
| Verify      | `./scripts/verify.sh` |
| Verify (strict) | `REQUIRE_TOOLING=1 ./scripts/verify.sh` |
| Verify one check | `./scripts/verify.sh --only test` |
| List checks     | `./scripts/verify.sh --list` |
| Check scope     | `SCOPE_PATHS="src/ tests/" ./scripts/verify.sh` |
| Check licenses  | `./scripts/check-licenses.sh` |
| Check docs      | `./scripts/check-docs.sh` |
| Check crew config | `./scripts/check-crew.sh` |
| Check the crew pin | `./scripts/check-pin.sh` |
| Check a handoff report | `./scripts/check-handoff.sh <file>` |
| Self-test       | `./scripts/selftest.sh` |
| Install git hook | `./scripts/install-hooks.sh` |
| Hire into a host (dry run) | `PROJECT_ROOT=<host> ./scripts/hire.sh --dry-run` |

Format, lint, typecheck, test and run commands are the **host's**, not the
crew's: the crew ships no stack and the host's wrapper runs `verify.sh` against
whatever the host configured. `REQUIRE_TOOLING=1` makes a run with no project
check fail, so a host's pipeline cannot pass on nothing; `REQUIRE_SCANNERS=1`
does the same for a skipped secrets or license scan. A toolchain the crew does not
discover is registered in the host's `scripts/verify.d/*.sh` (name order, exit 0
ok / 3 skipped / anything else failed), never by editing the wrapper. A skipped
check is named under `NOT PROVEN:` in the verdict.

`scripts/check-docs.sh` runs in crew mode by default. A host can point it at its
own tree — `CREW_MODE=host PROJECT_ROOT=<host> ./scripts/check-docs.sh` — and
`verify.sh` derives the mode the same way: the crew root is crew mode, any other
`PROJECT_ROOT` is host mode, and the host wrapper exports `host`.

## Working as a team

Agents are staffed by role, defined in `agents/roles/`, and the roster comes from
the project's `guild.conf` (`roles=`) rather than a fixed list. Do not
take on a role you were not given; request a handoff instead. The role floor
holds whatever the config says: an Inspector whenever a Builder is enabled,
and never the author of the change. The sequence below is the default path
through the enabled roles:

```
Captain → Builder → Gauntlet → Inspector → Scout → (human gate) → Dispatcher
```

Sentinel and Scribe join when the change touches security or docs; for a release
that changes setup, onboarding, or a user-facing workflow, Scout walks the
documented journey before Dispatcher prepares the release. The human owner
controls publishing.

- The **Inspector** must not be the agent that wrote the change.
- The **Captain** owns scope: it says what is in and out of the task.
- Each handoff carries an artifact: plan, diff, test report, or review notes. No
  verbal handoffs.
- Skills are opt-in, not ambient: the Captain resolves them from the
  config and names them in the brief's **Skills** section; load the ones named
  for your role, and say which you used in the final message.

## Guardrails (summary)

Full model and enforcement levels: `docs/guardrails.md`.

- **Stay in scope.** Change only what the task needs. Unrelated cleanup is a
  separate request.
- **Stay inside the repository.** No reading or writing outside it unless given
  an exact path.
- **No unrequested expansion.** No new dependencies, services, infrastructure,
  or "while I'm here" features.
- **No secrets in the repo.** Use `.env` (git-ignored); document required
  variables in `.env.example`.
- **No history surgery.** No force-push, rebase-rewrite, or deletion of others'
  work without explicit instruction.
- **Never claim a check you did not run.** Report failures and skipped checks
  plainly.
- **The pin is the version.** Prefer the overlay to editing the crew folder; a
  local edit is a fork, and `./scripts/check-pin.sh` reports it (`CREW_CLEAN=1`
  makes a dirty pin fail the gate).
- **Respect the tool-use and cost limits** in `docs/guardrails.md` §8: which
  commands are pre-approved, and the attempt and turn caps. Do not exceed them to
  get yourself unblocked — stop and escalate instead.
- **Human gate before irreversible external effects** — deploys, pushes to
  shared branches, publishing, migrations against real data, spend.

## Conventions

- Prefer editing existing files; keep the tree flat until a module needs its own
  directory.
- **One-line commits, no authorship.** `type: imperative summary` and nothing
  else: no body, no footers, no `Co-Authored-By`, no "Generated with" trailer.
  Rationale belongs in the diff, the docs it changes, and the PR text.
  Prefixes: `feat:`, `fix:`, `docs:`, `chore:`, `test:`, `refactor:`.
- Do not commit generated artifacts, build output, dependencies, or local env files.
- `.editorconfig` is authoritative for whitespace.

## Definition of done

An agent may call a task done only when all of the following hold:

1. The change matches the request — nothing extra was added "while in there".
2. `./scripts/verify.sh` passes, or the failure is reported explicitly.
3. New behavior has a test once a runner is configured.
4. Guardrails were not weakened silently: if a guardrail changed, the change is
   called out and justified in the final message.
5. `docs/` and this file are updated if the layout, commands, roles, or invariants
   changed.
6. The final message states what was checked, what was not, and any assumption made.
