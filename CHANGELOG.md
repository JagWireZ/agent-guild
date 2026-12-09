# Changelog

Written for adopters: each entry says what a copy of the template must change,
not what changed here. Versions follow SemVer; the `.template-version` file
records the version a copy was taken from.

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
