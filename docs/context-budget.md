# Context budget

Scope: what an agent loads before it starts, and the ceiling on it. Not in scope:
harness settings, model choice, or the cost of a task (`docs/guardrails.md` §8).

## The rule

A document is loaded only by the role that needs it. The always-loaded set is the
contract, the roster and the one page of rules for that role; everything else — a
skill, a workflow, a decision record — is pulled in when the task names it. This
is why skills are opt-in: loading the library to change one handler spends the
budget the task needs.

## Measured always-loaded set

Line counts at `0.7.0`, from `wc -l` on this tree. A host's `AGENTS.md` starts as
the scaffold below, filled in by `hire.sh`; its `guild.conf` is the installer's
default roster.

| Role | Files | Lines |
| --- | --- | --- |
| Captain | `AGENTS.md` (104) + `guild.conf` (30) + `CREW.md` (239) + `docs/guardrails.md` (246) | 619 |
| Builder | `AGENTS.md` + the brief + its one skill + `docs/guardrails.md` §2/§8 | ~300 |
| Inspector | `AGENTS.md` + the brief + `agents/skills/review-diff.md` (64) + `docs/guardrails.md` §2 | ~280 |

The Builder and Inspector rows are approximate because the brief is written per
task and the section slices are not whole files; each loads only the skill the
Captain named in the brief. The Inspector reads the diff, not the tree.

## Budget

| Budget | Ceiling | Today | Restoring headroom |
| --- | --- | --- | --- |
| `agents/templates/AGENTS.host.md` | 200 lines | 104 | Move host detail to `docs/hiring.md` and link it |
| Captain's set | 800 lines | 619 | Split `docs/guardrails.md` before adding to it; link the rest |

The Captain's set is the scaffold, the installer's default `guild.conf` (30
lines), `CREW.md` and `docs/guardrails.md`. Forty of the 800 are reserved for
`guild.conf`, so the three crew-owned files may not exceed 760 lines.

`scripts/selftest.sh` enforces both numbers with `wc -l`: a page that grows the
set beyond a ceiling fails the crew's own suite instead of degrading it silently.
`docs/` pages outside the set are not loaded by any role until a task names them,
so they can be long.

## Raising a budget

A ceiling moves in the same change that needs it, and says which role's set grew,
by how much, and what was removed or moved behind a link. A raise with no offset
is a decision worth recording in `docs/decisions/`.
