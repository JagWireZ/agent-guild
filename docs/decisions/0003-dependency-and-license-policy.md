# 0003. Dependency and license policy

- Status: accepted
- Date: 2026-12-09

## Context

Every dependency is code we ship and cannot review fully, and an agent adds one
freely unless something stops it. License terms are a business decision rather
than a matter of taste: `0002` shows how easily a copyleft obligation enters
through a tool nobody thought of as a dependency.

## Decision

Dependencies must fall inside a **permissive allow-list**: MIT, Apache-2.0,
BSD-2-Clause, BSD-3-Clause, ISC, 0BSD, MPL-2.0, BlueOak-1.0.0, CC0-1.0,
CC-BY-3.0.

The last three are on the list because the approved tooling needs them, not
because a project chose them: `license-checker` reaches **BlueOak-1.0.0** through
`readdir-scoped-modules` -> `graceful-fs`, **CC0-1.0** through `spdx-correct` ->
`spdx-license-ids`, and **CC-BY-3.0** through `spdx-expression-parse` ->
`spdx-exceptions`. All three are permissive or public-domain data licenses, none
is copyleft.

- Copyleft licenses (GPL, LGPL, AGPL) and anything unlisted require the owner's
  explicit approval, recorded in the PR or task text with the reason.
- The **owner approves every new dependency.** An agent may propose one; it may
  not adopt one.
- The check runs over installed dependencies, so a transitive dependency is
  covered without anyone remembering it.

## Consequences

- The enforcement is a license checker over the dependency tree, per ecosystem:
  `license-checker` for Node, `pip-licenses` for Python, `go-licenses` for Go,
  `cargo-deny` for Rust. `scripts/check-licenses.sh` implements it and
  `scripts/verify.sh` runs it; an ecosystem whose checker is absent reports
  `skipped`, and the registry keeps that gap.
- The exception path is a human note, not a mechanism: auditable, unenforced.
- MPL-2.0 is allowed because its copyleft is file-level and does not reach our
  code; LGPL is not, because linking rules are not worth adjudicating per project.
- Expressions are read as SPDX: `WITH` > `AND` > `OR`, with parentheses honoured.
  `OR` is a choice (either allowed license is sufficient), `AND` requires every
  side, and `WITH` needs an allowed base plus a listed permissive exception
  (`llvm-exception`). An expression that does not parse fails closed.
- Valid SPDX ids outside the list (`Unlicense`, `BSD-3-Clause-Clear`) and
  non-permissive `WITH` exceptions take the owner-exception path; they are not
  rejected as malformed. `MIT/X11` is canonicalized to MIT.
- A polyglot project needs more than one checker. Assuming one is a silent gap.
- The allow-list had to grow to cover the checker's own dependency tree. A license
  gate that fails on the tool enforcing it is a gate every adopter switches off in
  their first hour. Found by the Phase 3 dry run, not by review.
