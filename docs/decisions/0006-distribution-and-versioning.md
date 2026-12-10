# 0006. Distribution as a git template, versioned with tags

- Status: accepted
- Date: 2026-12-09

## Context

Adopters copy the tree once and then live with that copy. Without versions there
is no way to ask "what changed since I copied this", and every change the
template makes is invisible to everyone who already adopted it.

A CLI scaffolder (`create-agentic-team`) would be a nicer first five minutes and
a second product: its own release process, tests, and failure modes.

## Decision

Distribute as a **git template repository** with **SemVer tags** and a
`CHANGELOG.md` written for **adopters**, not for us: each entry says what a copy
must change, not what changed here. Tag `v0.1.0` at the readiness sign-off; the
tag is the human release gate, and `.template-version` records the version a copy
was taken from.

One canonical repository; if [0004](./0004-hosting-and-default-branch.md) needs a
second host, mirror it. The mirror is never edited.

## Consequences

- Upgrades are diff-and-apply, so the changelog must be honest about
  template-only files — including this README, `docs/template-history/` (which
  holds the retired decision log), and anything under `agents/` an adopter is
  meant to rewrite.
- Tags are the only upgrade boundary. A change that lands without a version bump
  is, in practice, invisible.
- The scaffolder is deferred, not rejected. Revisit when adoption volume makes
  the copy-me step the actual bottleneck.
- No publishing infrastructure, registry account, or release credential is
  needed, so nothing here creates a new secret to manage.

## Update: delivery as a configured crew folder (2026-12-10)

[0007](./0007-crew-as-subfolder.md) adds a second distribution model: the tree
can be adopted as an `agent-guild/` folder inside a host project, staffed by a
`guild.conf` roster and delivered by git submodule (recommended),
`git clone`, or plain copy, with the same layout in all three. For those adopters an upgrade is **pin-and-replace** — move the submodule
SHA or tag — rather than only diff-and-apply. The changelog written for copy
adopters and the tag-as-upgrade-boundary rule still apply to every form. The
project is **Agent Guild**, the folder `agent-guild/` and the roster
`guild.conf`; names and layout are recorded in
[0007](./0007-crew-as-subfolder.md).
