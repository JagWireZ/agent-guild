# Guardrails

Guardrails are the rules that keep agent work reviewable, reversible, and honest.
They are only worth writing down if each one names **how it is enforced**. This
document is the registry: every rule, its level, and its owner.

## Enforcement levels

| Level | Meaning | Breaking it means |
| --- | --- | --- |
| **Enforced** | A command fails, or the action is technically impossible without a human | `scripts/verify.sh` exits non-zero, or the action was blocked |
| **Documented** | Written here and in `CREW.md`; a human reviews the diff | Inspector must call it out explicitly |
| **Advisory** | Guidance and taste; not mechanically checked | Discussed in review, not a failure |

Never upgrade a rule to "enforced" without a command that proves it, and never
leave a rule labeled "enforced" after its check is removed.

## Registry

### 1. Scope

- **Stay in scope.** Only what the task requires; unrelated cleanup is a separate
  request. — *Documented*
- **No unrequested dependencies, services, or infrastructure.** Adding a
  third-party service requires the human to approve it, including cost. — *Documented*
- **Dependency licenses stay inside the allow-list** in `decisions/0003`
  (permissive, plus three data licenses the approved tooling itself needs).
  Anything else needs the owner's recorded exception. — *Enforced over installed
  dependencies by `scripts/check-licenses.sh`: Node is scanned natively, Go and
  Python via `go-licenses` and `pip-licenses`, Rust via `cargo-deny`; an
  ecosystem whose checker is absent is reported `skipped`, not `pass`.
  Expressions are read as SPDX (`WITH` > `AND` > `OR`, parentheses honoured):
  `OR` is a choice, `AND` requires every side, and an expression that does not
  parse fails closed. The approval itself remains a human gate: Documented.*
- **Changes stay inside the task's declared paths.** The agent proposes the path
  set, the human approves it, and a file outside it is scope creep even when the
  change is an improvement. — *Opt-in enforced: `SCOPE_PATHS="src/ tests/"
  ./scripts/verify.sh` fails and names every changed file outside the list. Not
  labeled Enforced, because leaving the variable unset disables the check.*

### 2. Blast radius

- **Repository-confined.** No reads or writes outside the repository unless the
  human gives an exact path. — *Documented*
- **No history surgery.** No force-push, commit rewriting, or deleting others'
  work without explicit instruction. — *Documented*
- **Irreversible external effects need a human gate.** All five stay with the
  human owner; no agent holds approval for any of them:
  1. deploy or publish outside the repository,
  2. push to a shared branch,
  3. package, library, or crew release,
  4. any spend,
  5. any migration against real data.
  — *Documented. The human is the only gate until a required CI check exists
  (`docs/ci-contract.md`), and two hosts mean two policies (`decisions/0004`)*
- **Destructive commands are never run to "clean up"** (`rm -rf`, `DROP`,
  `git reset --hard`). — *Documented*

### 3. Secrets and data

- **No secrets in the repo.** `.env` is git-ignored; required keys are documented
  by name in `.env.example`. — *Enforced by `.gitignore` for env files, and by
  the scanner below for everything else*
- **No real user data in fixtures, tests, or logs.** — *Documented*
- **Secret scanning in CI.** gitleaks, preinstalled only; `skipped` when the
  binary is absent, never `pass` (`decisions/0002`). — *Enforced when gitleaks
  is installed: `verify.sh` scans the working tree and fails on a finding.
  Reports `skipped` when the binary is absent; history scanning is a separate
  release/CI step, not part of the per-change gate. CI inherits the working-tree
  scan by running the same script.*

### 4. Truthfulness

- **Never claim a check you did not run.** Report skipped, failed, and unrun
  checks explicitly. — *Documented*
- **No false "done".** The definition of done in `CREW.md` is the only bar. — *Documented*
- **No weakening of checks to make them pass** (skipped tests, relaxed
  assertions, error swallowing, lint suppressions). If the requested behavior
  needs it, say so and verify that behavior directly. — *Documented*
- **Unverified is stated as unverified.** A UI change not looked at is reported
  as not viewed. — *Documented*

### 5. Verification

- **One entry point.** `./scripts/verify.sh` must pass before "done". — *Enforced*
- **Any pipeline runs the same command.** A CI adapter does checkout + `bash ./scripts/verify.sh` at the host root; discovery logic is never duplicated in YAML, and providers are never committed to the crew. The host sets `REQUIRE_TOOLING=1` in that pipeline; the crew only supplies the command. — *Documented*
- **A required gate blocks merges.** Provider-specific: required status check / branch policy. — *Documented, not enforced here*
- **The project layout is the host's to define.** The docs check requires every
  path named in `AGENTS.md` to exist. With `layout=` set in `guild.conf`, every
  listed path must exist and every top-level folder must be listed; with the key
  unset, an unlisted top-level folder is a notice, not a failure. — *Enforced for
  the crew in both directions by `scripts/check-docs.sh`; opt-in for a host,
  because the crew cannot know a host's layout before the host does. A config may
  tighten this check, never weaken it: there is no key that removes it.*
- **A green run names what it did not prove.** Every skipped check is printed
  under `NOT PROVEN:` before the summary, and the exit status stays honest. A
  pipeline that needs proof turns a skip into a failure with
  `REQUIRE_SCANNERS=1`. — *Enforced by `scripts/verify.sh`: the verdict lists
  the skipped checks, and that switch makes a skipped `secrets` or `licenses`
  scan exit 1.*
- **The crew pin is the version, and it stays clean.** The pinned folder is at a
  tag and carries no local edit; a dirty pin or a HEAD that is not a tag is a
  fork that can disagree with `crew_version`. — *Documented as a warning:
  `scripts/check-pin.sh`, run by `verify.sh` as the `pin` check, prints the tag
  or names the changed paths and still exits 0. Enforced over local edits when
  `CREW_CLEAN=1`: a dirty pin then fails the gate. A copied crew has no pin, so
  the check reports `skipped`.*
- **Verification stays proportional** to the change; no broad suites for a typo.
  — *Advisory*
- **Pre-commit hook running `verify.sh`.** — *Enforced once installed (opt-in):
  `./scripts/install-hooks.sh`. Bypassable with `git commit --no-verify`, and
  nothing installs it automatically.*

### 6. Knowledge

- **Decisions are recorded** in `docs/decisions/` when reversal is expensive. — *Documented*
- **Docs change with the code** they describe. — *Documented*
- **Handoffs carry artifacts**, never verbal summaries. — *Documented*
- **Task artifacts have one home:** `<crew_dir>/.crew/tasks/<task-id>/` holds
  `brief.md`, `test-report.md`, `review.md` and `acceptance-report.md`.
  `agents/prompts/task-brief.md`
  is read-only input: copy it, never edit it in place. — *Documented. `.crew/`
  is scratch: it survives context loss on one machine, not a clone, and
  `git clean -xdf` in the crew folder deletes it. It is git-ignored, so it never
  marks the pin dirty; only the host's `docs/` is durable, and a decision that
  must survive goes to `docs/decisions/`.*
- **Handoff slots are fixed:** a report carries `Verdict:` (PASS, FAIL or
  BLOCKED), a command status (`exit=<n>`, `exit <n>` or `Exit status: <n>`), a
  `Not run:` or `Not checked:` line, and an artifact path
  (`.crew/tasks/<task>/<file>`). — *Enforced for the report shape by
  `scripts/check-handoff.sh <report>`, which fails naming every missing slot;
  run it before handing off. Whether a report was written at all stays
  Documented.*
- **A blocked agent stops and reports.** One message naming the blocker, two
  options, and a recommendation, then it waits. It does not take a fourth run at
  a failing approach, and it does not widen scope to get itself unblocked.

### 7. Team

- **Inspector is not the author.** — *Documented. `agents/workflows/` states the
  convention but ships no executable workflow, so nothing fails when it is
  broken; the human gate is the enforcement.*
- **Roles are assigned explicitly**; an agent does not self-promote into a role.
  — *Documented*
- **Skills are named** in the final report when used. — *Advisory*
- **Roles come from the config**: `roles=` in `guild.conf` names the
  staffed roles, so the team is the roster the project asked for, not a fixed
  list. Sentinel sees every dependency, secret, or configuration change when it
  is enabled; Scribe, Scout and Dispatcher are invoked per task. — *Documented for
  the roster as a whole; whether an agent actually holds the role is not
  observable.*
- **The role floor holds:** an Inspector whenever a Builder is enabled, and
  the Inspector is never the author of the change. — *Enforced for the floor by
  `scripts/check-crew.sh`: a config with `builder` and no `inspector` fails
  the `crew` check, and `verify.sh` counts it as a failure. Author identity stays
  **Documented**: no command proves who wrote a change.*

### 8. Tool use and cost

What an agent may run unsupervised:

- **Free:** reads, searches, `git status`/`diff`/`log`, linters, type checks,
  tests, `./scripts/verify.sh`, dependency installs into a project-local
  directory or virtual environment, and `git commit` of its own work.
- **Ask first:** network calls beyond package installation, `git push`, any
  deploy or publish, `rm -rf` and other destructive commands, `git reset --hard`,
  database migrations, and anything that spends money.

Limits, sized to stop a runaway agent rather than a legitimate one:

- **3 attempts** per failing check, then stop and escalate. A fourth identical
  attempt is a failure of the agent, not of the check.
- **40 agent turns** per task, then stop and report what remains. Re-briefing is
  the human's call, not a silent continuation.
- **A daily spend cap**, set by the human before the run. The figure is not
  stored here; record the value used in the task report.

The **model** a role runs on is the harness's setting, not the crew's. A host
may record a label in `guild.conf` (`model.all`, `model.<role>`) and the Captain
copies it into the brief's Model column; the `crew` check validates the key's
shape and that the role is enabled, never the model name. — *Documented: no
command can read the model a harness actually ran, so the crew never calls a
model setting Enforced.*

— *Documented. The attempt and turn caps are enforced by the harness that runs
an agent, not by `scripts/verify.sh`, which cannot police its own budget. No
command in this repository proves them, so they stay `Documented`.*

### Limits the config may tighten

A host's `guild.conf` may set the two caps **below** these defaults,
never above. Schema: [`crew-config.md`](./crew-config.md).

| Key | Default and ceiling | Configurable |
| --- | --- | --- |
| `max_attempts` | 3 | Down only; a value above 3 fails the `crew` check |
| `max_turns` | 40 | Down only; a value above 40 fails the `crew` check |

The five human gates in §2 are not keys at all: no config value adds, removes or
weakens one, and the ceilings themselves (3 and 40) are fixed. A lower limit is a
tightening and needs no approval; moving a ceiling needs the human and a change
to this registry.

`scripts/check-crew.sh`, run by `verify.sh` as the `crew` check, *Enforces* the
file's own rules: unknown keys, duplicate keys, malformed lines, missing values,
URLs or absolute paths, a missing role, skill or stack note, the Inspector floor
(a `builder` with no `inspector`), and both ceilings. It does not enforce
obedience: whether a harness honours a lowered cap is outside this repository,
so the caps stay `Documented` as enforcement.

## Gaps

A green gate is not the same as a proven one. Four of the crew's own checks
report `skipped` on a fresh crew checkout (`secrets`, `licenses`, `crew`, `pin`),
and a fresh host skips more; `verify.sh` prints those names under `NOT PROVEN:`
so the verdict says what it did not check. Set `REQUIRE_SCANNERS=1` where a skip must
fail the build.

The following are accepted gaps in the crew. Each names who closes it — the
crew, with a script or a rule here, or the host, with its pipeline and its own
policy. Promote a gap to a rule here as its enforcement lands:

- No pipeline executes `verify.sh` automatically: "enforced" currently means
  "enforced when run", or when the opt-in pre-commit hook is installed.
  Adapters belong to the host, and a host on two forges has two of them to
  configure (`docs/ci-contract.md`, `decisions/0004`). Strict mode
  (`REQUIRE_TOOLING=1`) is available for the host's pipeline to set.
- License checking covers Node out of the box; Go, Python and Rust depend on
  `go-licenses`, `pip-licenses` and `cargo-deny` being installed, and report
  `skipped` otherwise. A polyglot project needs every checker present.
- Cost and rate limits (§8) are harness settings, not repository checks. No spend
  ceiling is enforced here, and no command can verify one.
- Diff scope is opt-in by design: with `SCOPE_PATHS` unset, `verify.sh` checks
  no paths at all, so the guardrail holds only when the host's task sets it; the
  crew cannot know a host's declared paths. The base defaults to the merge base
  with `origin/master`; a clean tree at the base now fails loudly instead of
  passing vacuously.
- A dirty crew pin warns but does not fail by default: a host may fork the crew
  knowingly. `CREW_CLEAN=1` closes that gap; until the host sets it, the rule is
  `Documented`.

## Changing a guardrail

1. Propose the change and state which rule it affects.
2. If weakening, explain why and what replaces the protection.
3. Update this registry in the same commit; do not leave stale levels.
4. The human approves any change to an *Enforced* rule.
