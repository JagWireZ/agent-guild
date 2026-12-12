# Compatibility and support policy

A host pins one crew version and upgrades by moving the pin
([`hiring.md`](./hiring.md)). This page says what a version number promises, what
a minor release may change in a host-owned file, and what a mismatch means.

## Versioning

[`CHANGELOG.md`](../CHANGELOG.md) is written for hosts: each entry says what a
host must do when it moves the pin, not what changed in the crew. Tags are the
only upgrade boundary — a change that lands without a tag is, in practice,
invisible to a host. How a tag is gated, tagged and smoke-tested before it is
published: [`releasing.md`](./releasing.md).

| Bump | May contain | What a host must do |
| --- | --- | --- |
| **Major** | A breaking change to the host contract: a renamed or removed `guild.conf` key, a changed default, a removed role or skill, a required new host-owned file, a renamed crew path | Read the upgrade notes and make the change before or with the pin move |
| **Minor** | New roles, skills, stack notes, checks, docs and optional config keys with safe defaults | Nothing, unless the changelog entry says a host-owned file needs a hand edit |
| **Patch** | Fixes to messages, docs and checks that change no interface | Nothing |

`0.x` is pre-1.0: while the major number is `0`, a minor release may still break
the host contract, and the changelog entry is then the authority rather than the
table above. Every breaking change is marked **Breaking** in the changelog.

## What a minor may change in `guild.conf`

A minor release may:

- add a key, with a default that preserves the current behavior,
- add values a host can opt into (a new role, skill or stack note),
- add checks to `verify.sh` and new optional scanners,
- change prose, messages and docs.

A minor release may not:

- rename or remove a key, or change an existing key's meaning,
- change `crew_dir` or `overlay_dir` defaults,
- require a new host-owned file without saying so under **Upgrade notes**,
- raise the `max_attempts` (3) or `max_turns` (40) ceilings. Those move only with
  a documented guardrail change.

## One crew version per host

`crew_version` in `guild.conf` must equal the crew folder's `.template-version`.
There is no range syntax and no compatibility window inside a pin: the value a
host declares is the version it is running.

- **Mismatch** — a host-declared version newer or older than the folder — fails
  the `crew` check, which `verify.sh` counts as a failure, not a warning. Fix the
  pin or the config; do not edit either into agreement silently.
- **No config** reports `skipped` (exit 3) and is never a pass.
- **Missing `.template-version`** in the crew folder also fails the `crew` check:
  the folder is not a usable crew checkout.

`.template-version` is a crew-internal name kept for compatibility. Hosts read and
set `crew_version`; they never read the file directly.

## Requirements

The crew's checks need `bash`, `git`, and standard POSIX tools on Linux x86_64.
Windows needs Git Bash or WSL. Optional checks report `skipped` — never `pass` —
when their binary is absent: `gitleaks` for secret scanning, `go-licenses`,
`pip-licenses` or `cargo-deny` for non-Node license checks.

## Deprecation

Something a host relies on is deprecated before it is removed:

1. It is listed under **Deprecated** in the changelog, with the replacement.
2. It keeps working for at least one minor release after that notice.
3. It is removed in a major release, with an upgrade note naming the replacement.

A crew path a host owns (its `AGENTS.md`, `scripts/verify.sh`, `guild.conf`) is
never removed this way: it is written once and belongs to the host. Only the
crew's own inputs and interfaces are subject to this policy.

## Support

This is a pre-1.0 library maintained in the open. There is no support window, no
LTS tag and no back-porting of fixes to older tags: the supported version is the
latest tag, and the way to get a fix is to move the pin. Report a bug with the
recipe in [`contributing.md`](./contributing.md); an unreported bug is not
tracked.
