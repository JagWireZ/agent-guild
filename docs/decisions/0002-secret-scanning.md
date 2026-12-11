# 0002. Secret scanning with gitleaks, preinstalled only

- Status: accepted
- Date: 2026-12-09

## Context

A credential committed to history is the most expensive kind of leak: deleting the
file does not delete the string, and rotating it is somebody else's weekend. A
scanner that runs nowhere prevents nothing, so the choice had to be one an
adopter can actually execute.

The two obvious options differ in ways that matter for a template handed to
strangers: license, network behavior, and maintenance status.

## Decision

Use **gitleaks** (MIT), invoked as a **preinstalled binary**. A build never
fetches a third-party binary. When the binary is absent the check reports
`skipped` explicitly — never `pass`, per `docs/ci-contract.md` rule 5.

Two alternatives were rejected:

- **TruffleHog** is AGPL-3.0, which turns a scanner choice into a licensing
  question ([0003](./0003-dependency-and-license-policy.md)), and it verifies
  findings by calling provider APIs by default. That sends candidate credentials
  off the machine and makes the check depend on someone else's uptime.
- **Betterleaks** (MIT, by the gitleaks authors) is the more actively developed
  successor, but it is young and in a v1→v2 transition. Wrong bet for a template
  whose checks will be run by people who never read this file.

gitleaks has been security-patches-only since May 2026. For a regex-and-entropy
rule set that changes slowly, that is acceptable; revisit when Betterleaks v2
settles.

## Consequences

- The per-change gate scans the **working tree** (`gitleaks dir`). A secret that
  already reached history is not caught by it: history scanning (`gitleaks git`)
  is a separate release/CI step, and a leaked credential is rotated whether or
  not the scan runs. The rationale above is about history, so the two are stated
  separately rather than implying the gate covers both.
- False positives are triaged by a human, because nothing verifies whether a
  match is live. Expect allowlist entries in a `.gitleaks.toml` for fixtures.
- The `skipped` path is load-bearing: a log that says `skipped` is not a clean
  log, and an inspector must read it that way.
