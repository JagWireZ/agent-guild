# Python stack notes

Scope: commands specific to a Python project, as `scripts/verify.sh` and
`scripts/check-licenses.sh` already discover them. Not a skill: load it only when
the project's config lists `stack_notes=python`, and add a sibling file here for
another stack.

Status: **Draft.** No skill has run on Python yet. The commands below are read
from the two scripts, not recorded from a Python project's run; the Node stack
notes carry the only proof (`docs/decisions/0005`).

## Checks

`verify.sh` discovers Python tooling only when the project has `pyproject.toml`
or `setup.cfg`, and only for tools already on `PATH`:

| Check | Runs | `verify.sh --only` |
| --- | --- | --- |
| ruff | `ruff check .` | `ruff` |
| mypy | `mypy .` | `mypy` |
| pytest | `pytest -q` | `pytest` |

`--only test` is the portable alias: it selects whichever test runner the script
found, so on this stack it means pytest, exactly as it means `vitest` in
[`node.md`](./node.md). Prefer `test` in a skill unless the note is specifically
about one runner.

Discovered is not configured. A tool that is not installed is never registered,
so `--list` and a normal run simply omit it — and that is not a pass:
`REQUIRE_TOOLING=1` exits `1` when no project check ran at all, and a `pytest`
run that collects no tests exits `5`, which `verify.sh` counts as a failed check
rather than an empty success.

## Commands skills do not spell out

- Isolated environment: `python3 -m venv .venv && . .venv/bin/activate`, then
  `pip install ruff mypy pytest pip-licenses`. These are the project's
  development tools; the crew itself adds no runtime dependency
  (`docs/decisions/0003`).
- Typecheck configuration belongs in `pyproject.toml` under `[tool.mypy]`;
  `mypy .` reads it, so there is no second command to invent.
- Direct dependencies: `pip list --not-required --format=freeze`.
- Suite summary without color: `NO_COLOR=1 pytest -q`.
- Licenses: `pip-licenses --format=json`. `check-licenses.sh` reads that stream
  for every installed dependency when `pip-licenses` is present; its allow-list
  and `WITH`-exception rule live in `scripts/check-licenses.sh` and
  `docs/decisions/0003`.

## Notes

- `pytest -q` exits `5` when it collects no tests. A suite that runs zero tests
  proves nothing, and `verify.sh` reports the code as a failure.
- `pip-licenses` is a separate tool, not a pytest plugin. Without it the license
  gate prints `python: skipped (pip-licenses not installed)` and returns `3` when
  nothing else could be inspected — a skip, never a pass.
- `ruff check .` is lint only. `verify.sh` has no format step, so `ruff format
  --check` is not part of the gate; adding it is a project decision, not an edit
  to the script's discovery.
- `mypy .` on untyped code checks very little. Add `[tool.mypy] strict = true`
  and annotations, or say plainly that the typecheck is shallow.
- The license gate canonicalizes pip-licenses' human names (`MIT License` →
  `mit`) and evaluates `or` / `and` / `WITH` expressions; a string it does not
  recognize fails the check instead of passing quietly.
