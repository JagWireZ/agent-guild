# 0003. Dependency and licence policy

- Status: accepted
- Date: 2026-12-09

## Context

Every dependency is code we ship and cannot review fully, and an agent adds one
freely unless something stops it. Licence terms are a business decision rather
than a matter of taste: `0002` shows how easily a copyleft obligation enters
through a tool nobody thought of as a dependency.

## Decision

Dependencies must fall inside a **permissive allow-list**: MIT, Apache-2.0,
BSD-2-Clause, BSD-3-Clause, ISC, 0BSD, MPL-2.0.

- Copyleft licences (GPL, LGPL, AGPL) and anything unlisted require the owner's
  explicit approval, recorded in the PR or task text with the reason.
- The **owner approves every new dependency.** An agent may propose one; it may
  not adopt one.
- The check runs over installed dependencies, so a transitive dependency is
  covered without anyone remembering it.

## Consequences

- The enforcement is a licence checker over the dependency tree, per ecosystem:
  `license-checker` for Node, `pip-licenses` for Python, `go-licenses` for Go,
  `cargo-deny` for Rust. `scripts/check-licenses.sh` implements it and
  `scripts/verify.sh` runs it; an ecosystem whose checker is absent reports
  `skipped`, and the registry keeps that gap.
- The exception path is a human note, not a mechanism: auditable, unenforced.
- MPL-2.0 is allowed because its copyleft is file-level and does not reach our
  code; LGPL is not, because linking rules are not worth adjudicating per project.
- A polyglot project needs more than one checker. Assuming one is a silent gap.
