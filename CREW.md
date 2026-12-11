# CREW.md

This is the contract for any AI agent working on **Agent Guild** itself — the
crew, not a project that adopts it. It is a baseline template for hiring an
agentic coding team. Read this first, then `README.md` and `docs/guardrails.md`.

It is not a host's contract. A project that adopts the crew keeps its own
`AGENTS.md` at its root, written from `agents/templates/AGENTS.host.md`, and that
is the only contract an agent loads there. This repository ships no `AGENTS.md`,
so a crew checkout can never override the host's.

## What this repository is

A copy-me starting point, not an application. It ships the parts of a working
relationship with AI agents that are expensive to retrofit:

- a written contract (`CREW.md`, plus a host-facing template) with explicit
  boundaries and a definition of done,
- guardrails with named enforcement levels (`docs/guardrails.md`),
- a role catalog so agents are staffed deliberately instead of generically
  (`agents/roles/`),
- a skills library that agents pull in on demand (`agents/skills/`),
- knowledge that survives context loss (`docs/`), and
- one command every agent must run before saying "done" (`scripts/verify.sh`).

Keep it generic. Project-specific facts belong in a project's own `docs/`, not in
the template's defaults.

## Project status

Freshly bootstrapped; no stack chosen. The layout is language-agnostic. When you
pick a stack, update the **Commands** table below and `docs/architecture.md` —
that file is the single source of truth for the stack — in the same change that
introduces it.

## Layout

```
.
├── CREW.md                # this crew's maintenance contract (not a host's)
├── README.md              # human-facing overview and quickstart
├── LICENSE                # MIT
├── CHANGELOG.md           # adopter-facing changes; what a copy must do
├── .template-version      # version a copy was taken from
├── docs/                  # durable knowledge, not code
│   ├── architecture.md    # how the system is put together
│   ├── conventions.md     # naming, commits, testing, review
│   ├── guardrails.md      # what agents may/may not do, and how it is enforced
│   ├── ci-contract.md     # what any pipeline must do; provider-independent
│   ├── crew-config.md     # the host roster file: keys, format, validation
│   ├── meet-the-team.md   # the roster in plain language, one portrait per role
│   ├── avatars/           # portraits used by meet-the-team.md
│   ├── decisions/         # one ADR per irreversible or surprising choice
│   └── template-history/  # how this template was built; adopters delete it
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
│   ├── templates/         # files a host copies once: AGENTS.host.md, verify.host.sh
│   └── workflows/         # multi-role sequences with human checkpoints
├── src/                   # production code (split by module as it grows)
├── tests/                 # tests mirroring src/
└── scripts/               # repository automation
    ├── verify.sh          # the one command that must pass before "done"
    ├── selftest.sh        # regression tests for the checks themselves
    ├── check-docs.sh      # links, ADR index, catalogs, layout, stale refs
    ├── check-crew.sh      # host roster: roles, skills, stack notes, limits
    ├── install-hooks.sh   # opt-in pre-commit hook -> verify.sh
    ├── check-scope.sh     # opt-in diff-scope check (SCOPE_PATHS)
    └── check-licenses.sh  # dependency license allow-list
```

Every path above exists in this repository; `check-docs.sh` fails if a listed
path is missing or a top-level path is unlisted. A project that adopts the crew
keeps a different, smaller root — its own files, which are templates here and
never this repository's own layout:

| Host path | Source |
| --- | --- |
| `AGENTS.md` | copy of `agents/templates/AGENTS.host.md`, rewritten for the project |
| `guild.conf` | written from the schema in `docs/crew-config.md` |
| `scripts/verify.sh` | copy of `agents/templates/verify.host.sh` |
| `agent-guild/` | this repository: submodule, clone or plain copy |
| `crew-local/` | optional overlay at crew-relative paths; a name in both resolves to the overlay |

A crew checkout contains no `AGENTS.md`, so the host's root `AGENTS.md` is the
only contract an agent loads. Those host paths are deliberately not entries in
the tree above: this repository does not run as a host, and its layout check
would rightly report them missing.

Placement rules:

- Production code in `src/`; tests in `tests/` mirroring the `src/` path.
- Anything an agent needs to repeat goes in `agents/skills/`, not in chat.
- A file a host copies once at adoption (its contract, its wrapper) ships in
  `agents/templates/`; it is a template, never the crew's own contract or wrapper.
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
a failure. With nothing configured it says so and exits 0. As soon as real
commands exist, add them to the table and make `verify.sh` run them.

**This template vendors no CI provider.** A pipeline is an adapter in an
instantiated project: checkout, then `bash ./scripts/verify.sh`, exit status is
the gate. Do not add `.github/`, `.gitlab-ci.yml`, `azure-pipelines.yml`,
`buildspec.yml`, or a `Jenkinsfile` here. Contract: `docs/ci-contract.md`.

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
| Self-test       | `./scripts/selftest.sh` |
| Install git hook | `./scripts/install-hooks.sh` |
| Format      | _not configured yet_ |
| Lint        | _not configured yet_ |
| Typecheck   | _not configured yet_ |
| Test        | _not configured yet_ |
| Run locally | _not configured yet_ |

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
Captain → Builder → Gauntlet → Inspector → (human gate) → Dispatcher
```

Sentinel and Scribe join when the change touches security or docs; a release is
prepared by Dispatcher and the human owner controls publishing.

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
