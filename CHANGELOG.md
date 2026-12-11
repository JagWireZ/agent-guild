# Changelog

Written for hosts: each entry says what a host must do when it moves the pin,
not what changed here. Versions follow SemVer; `.template-version` is the crew's
own version file, and `crew_version` in `guild.conf` must match it.

Entries up to `0.3.0` describe the copy era and are kept as history. Read "a copy
of the template" in them as "a pinned crew folder"; the hire story is
[`docs/hiring.md`](./docs/hiring.md).

## [Unreleased]

### Added

- `scripts/hire.sh`: the one-shot installer. It writes `guild.conf`,
  `scripts/verify.sh` and `AGENTS.md` once, never overwrites an existing file,
  makes no commit and needs no network; `--dry-run` prints the plan and writes
  nothing. The manual equivalent is documented in `docs/hiring.md`.
- `docs/hiring.md`, `docs/contributing.md` and `docs/compatibility.md`: what a
  host gets and owns, how to report a crew bug without editing the crew, and what
  a version number promises.

### Changed

- Roles are named by call sign — `captain`, `builder`, `gauntlet`, `inspector`,
  `sentinel`, `scribe`, `dispatcher` — with the craft kept as the role's
  description (`docs/decisions/0008`). The role files, the skill `owner:`
  headers and the catalog all use the call signs; the Inspector floor keeps its
  meaning (`builder` requires `inspector`).
- The documentation describes a crew **hired** into a host as a pinned
  `agent-guild/` folder (`docs/decisions/0009`), not a template to copy. The
  README, `CREW.md` and `docs/architecture.md` lead with the pin, not a clone.
- The crew repository no longer ships `src/` or `tests/`. A host owns both, and
  the crew's `verify.sh` discovers the host's tooling from the host root.
- `agents/skills/bootstrap-project.md` is retired: it installed a copy of the
  template into an empty project, and `scripts/hire.sh` replaces it. A first
  project now starts at `choose-stack`.

### Deprecated

- Cloning the crew repository *inside* a host, and copying the whole tree into an
  empty project. Both keep working for existing hosts; neither is documented as a
  way to hire (`docs/hiring.md` § Legacy forms).

### Upgrade notes

- Rename the values in `guild.conf`: `roles=`, every `skills.<role>` key, and
  any overlay skill's `owner:` line. The old craft names are gone, so a stale
  roster fails the `crew` check rather than silently staffing nobody.
- Nothing else is renamed: `.template-version`, `agents/templates/` and
  `docs/template-history/` keep their names. The first two are crew-internal; a
  host acts on `crew_version` in `guild.conf`.
- `hire.sh` is optional for an existing host. It never overwrites, so running it
  only fills in files the host does not already have; `--dry-run` shows which.
- `docs/template-history/` still uses the old craft names; it is history and
  needs no edit.

## [0.3.0] — 2026-12-10

The project is now **Agent Guild**. Only the names changed: the layout, the config
keys and the checks are the ones `0.2.0` shipped. Entries below use the current
names throughout: each records what that version's work added, and no tag was
ever created under any of them.

### Changed

- The project and its crew folder are **Agent Guild** and `agent-guild/`.
- The host roster is `guild.conf`. Its keys, schema, parser rules and validation
  are unchanged (`docs/crew-config.md`).
- `crew_dir` defaults to `agent-guild`, and `crew_version` must equal
  `.template-version`, now `0.3.0`.

### Upgrade notes

No released version precedes this one: the tag is still the owner's gate, and no
earlier name was ever tagged. If you are tracking the working tree, set
`crew_version=0.3.0` in `guild.conf` and re-run `./scripts/verify.sh`; a
`crew_version` that disagrees with `.template-version` fails the `crew` check.

## [0.2.0] — 2026-12-10

The crew can now live inside an existing project as an `agent-guild/`
subfolder instead of replacing that project's tree. Submodule, clone and plain
copy all use the same layout and the same commands.

### Added

- `guild.conf`: the host's roster — `crew_version`, `crew_dir`,
  `overlay_dir`, `roles`, `skills.<role>`, `skills.all`, `stack_notes`,
  `max_attempts`, `max_turns`. Schema and parser rules: `docs/crew-config.md`.
- `scripts/check-crew.sh`, wired into `verify.sh` as the `crew` check. It
  validates the roster and fails, naming the line, on a missing role, skill or
  stack note, a skill whose owner header names another role, `implementer`
  without `reviewer`, a limit above 3 attempts or 40 turns, a `crew_version`
  that disagrees with the crew's `.template-version`, an unknown or duplicate
  key, and a malformed or non-local value. Existing CI gains the check without
  any change: no config reports `skipped` (exit 3), and a skip is never a pass.
- `agents/templates/`: `AGENTS.host.md`, the host's contract, and
  `verify.host.sh`, the host's thin `scripts/verify.sh` wrapper.
- A machine-readable header block at the top of every `agents/skills/*.md`,
  declaring the owning role and the stacks it applies to. The human catalog
  stays in `agents/skills/README.md`.
- `agents/skills/stacks/python.md`: the Python commands `verify.sh` already
  discovers (`ruff check .`, `mypy .`, `pytest -q`, `pip-licenses`). No skill
  has been run on Python, so the catalog marks every skill `Draft` for that
  stack; only Node is proven (`docs/decisions/0005`).

### Changed

- The crew's contract is `CREW.md`, not `AGENTS.md`, and a crew checkout ships
  no `AGENTS.md`. A host's root `AGENTS.md` is therefore the only contract
  loaded, and a nested file can no longer override it.
- Every script resolves `PROJECT_ROOT` (the environment wins, else the parent of
  the script folder) and runs git as `git -C "$PROJECT_ROOT"`, so the checks act
  on the host from a subfolder, a clone, a copy or a submodule.
- The roster drives staffing and skills: there is no fixed seven-role team. The
  Orchestrator reads the config first, resolves `skills.<role>` plus
  `skills.all` with overlay precedence, and names them in the brief's new
  **Skills** section. The Reviewer floor still applies.
- `check-docs.sh` has crew and host modes; `verify.sh` derives the mode and runs
  `selftest.sh` only in crew mode, so a host never wires in the crew's own
  regression suite.
- `TEMP-CHECKLIST.md` and `TEMP-REVIEW-ACTIONS.md` moved to
  `docs/template-history/`; generated directories (`__pycache__`, `.venv`,
  caches, `node_modules`) no longer count as project layout.

### Upgrade notes

A copy of 0.1.0 is a repository root; 0.2.0 is a crew a host keeps in a subfolder.
Moving a copy forward:

1. Write your root `AGENTS.md` from `agents/templates/AGENTS.host.md`. The crew's
   old `AGENTS.md` is now `CREW.md` — rename it rather than keeping two
   contracts in one tree.
2. Move the crew into `agent-guild/` (submodule, clone or copy; commands in
   `README.md`). Keeping it at the repository root still works and still runs:
   the checks are project-root aware either way.
3. Add `guild.conf` with `crew_version=0.2.0` and your roster.
4. If the crew moved, replace the root `scripts/verify.sh` with
   `agents/templates/verify.host.sh`; the crew's own scripts now live under
   `agent-guild/scripts/`. A root-layout copy needs no change here.
5. Delete the old root `TEMP-CHECKLIST.md` and `TEMP-REVIEW-ACTIONS.md`; they
   are now under `docs/template-history/`, or delete that directory entirely.
6. Re-run `./scripts/verify.sh`. The new `crew` check reports `skipped` until a
   config exists, and `--list` now includes `crew`.

Submodule and clone adopters upgrade by moving the pin: check out the new tag,
bump `crew_version` to match `.template-version`, re-run `verify.sh`, commit the
pointer.

## [0.1.0] — 2026-12-09

First published version.

### Fixed

- `scripts/check-licenses.sh` now reads SPDX expressions with the correct
  precedence (`WITH` > `AND` > `OR`) and honours parentheses. Before this, an
  `AND` expression whose copyleft term came last was allowed.
- `scripts/check-scope.sh` defaults to the merge base with `origin/master`
  instead of plain `master`, fails loudly when the base is `HEAD` and the tree
  is clean, and matches non-ASCII filenames on their real path.
- `scripts/verify.sh` counts skipped checks in its summary line instead of
  printing "All N check(s) passed." while scanners were skipped.

### Added

- `scripts/selftest.sh`: regression tests for the checks above, run by
  `verify.sh`.
- `scripts/check-docs.sh`: relative links, ADR index, role and skill catalogs,
  the `AGENTS.md` layout, and stale cross-references.
- `verify.sh --list` and `verify.sh --only <check>`.
- `LICENSE` (MIT), `CHANGELOG.md`, and `.template-version`.

### Changed

- Strict mode (`REQUIRE_TOOLING=1`) now requires a test check, not just lint or
  typecheck.
- Reviewer independence is labeled `Documented`; no executable workflow exists.
- Template-construction briefs moved to `docs/template-history/`, which an
  adopter can delete in one step.

### Upgrade notes

- Re-run `./scripts/verify.sh`; the summary now names skipped checks.
- If you set `SCOPE_PATHS`, run the scope check on a task branch or pass
  `SCOPE_BASE=<sha>`; a clean tree at the base now fails instead of passing.
- Delete `docs/template-history/` and `TEMP-CHECKLIST.md` once you no longer
  need the template's decision record; nothing in the tree references them.
