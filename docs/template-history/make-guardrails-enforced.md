# Make the guardrails enforced, not aspirational

> Template-construction history, not an adopter task. `H<n>` references point at
> the retired `TEMP-CHECKLIST.md` decision log and are kept as provenance.

Scope: Phase 1 of `TEMP-CHECKLIST.md` — give each guardrail row that is currently
`Documented` or `Planned` either a check that fails or an honest label. Not in
scope: choosing a product stack, writing product code, vendoring any CI provider,
adding a runtime dependency without approval.

Owner role: Orchestrator wrote this brief. It hands work to Implementer, then
Tester, then Reviewer (never the author). Human gates are named below.

## State when this brief was written

- Baseline: commit `7680c12`, clean tree.
- `./scripts/verify.sh` exits `0` with **zero** checks run — the gap this phase
  closes first.
- `docs/ci-contract.md` is written and already promises
  `REQUIRE_TOOLING=1 ./scripts/verify.sh`; `scripts/verify.sh` does not implement
  it. The contract documents behavior that does not exist, which is why Slice 1
  comes before everything else.

## Slices

Do them one at a time, each as its own commit (`type: imperative summary`, one
line, no authorship). Tick the matching `TEMP-CHECKLIST.md` box in the same
change that implements it.

### Slice 1 — `REQUIRE_TOOLING` strict mode

Needs no dependency and no decision; start here.

- `scripts/verify.sh`: when `REQUIRE_TOOLING` is set to `1` and zero checks ran,
  print that no tooling is configured and exit non-zero. Default behavior is
  unchanged: a fresh copy still exits `0`.
- `docs/ci-contract.md`: move **Strict mode** from "Planned, not implemented" to
  implemented, and state that a pipeline sets it once a stack exists.
- `docs/guardrails.md`: remove or downgrade the matching Gaps bullet.

Acceptance:

Copy the working tree, not `HEAD`, so the check runs on the edited state and
without any `.git` directory to hide behind:

```bash
tmp=$(mktemp -d); tar -cf - --exclude=.git . | tar -x -C "$tmp"
bash "$tmp/scripts/verify.sh"; echo "default=$?"                      # 0
REQUIRE_TOOLING=1 bash "$tmp/scripts/verify.sh"; echo "strict=$?"     # non-zero
rm -rf "$tmp"
```

### Slice 2 — pre-commit hook, opt-in

- New `scripts/install-hooks.sh`: writes `.git/hooks/pre-commit` calling
  `bash ./scripts/verify.sh`; refuses to overwrite an existing hook unless
  passed `--force`; prints what it wrote.
- Document the install command where an adopter will find it (`README.md`
  adoption steps). No hook is installed automatically, and nothing is committed
  under `.git/`.

Acceptance: hook file exists and is executable after install; a deliberately
failing check makes the commit refuse; `./scripts/verify.sh` still exits `0`
on the final state.

### Slice 3 — diff-scope check

- New `scripts/check-scope.sh`: takes the allowed paths as arguments (globs) and
  a base ref — default `master` (`docs/decisions/0004`), overridable — lists
  files changed since that base, and exits non-zero listing any path outside the
  allowed set.
- Wire it into `scripts/verify.sh` only when `SCOPE_PATHS` is set, so a plain
  local run is unaffected. Update `docs/guardrails.md` scope row to say which
  level it now holds — it should not be called `Enforced` if it can be skipped by
  unsetting a variable.

Acceptance: a run with every changed file allowed exits `0`; a run with one
changed file outside the allowed set exits non-zero and names that file.

## Human gates — all four are now decided

The human answered every gate this brief was waiting on. Build them; do not
re-ask.

- **Secret scanning** (`docs/decisions/0002`): gitleaks, **preinstalled only** —
  a build never fetches a third-party binary. When the binary is absent, report
  `skipped` explicitly per `docs/ci-contract.md` rule 5, never `pass`.
- **Dependency allow-list and license check** (`docs/decisions/0003`): permissive
  allow-list (MIT, Apache-2.0, BSD-2, BSD-3, ISC, 0BSD, MPL-2.0); copyleft only by
  the owner's recorded exception. Implement the check over installed dependencies.
- **Permission model** and **cost / rate limits** (`docs/guardrails.md` §8): the
  command list, the 3-attempt and 40-turn caps, and the per-run spend cap are
  recorded policy. Cite them; do not invent different numbers.
- **Diff scope** (H5): opt-in blocking via `SCOPE_PATHS`, never labeled
  `Enforced` while unsetting a variable disables it.

## Not actionable in this repository

Branch protection and the provider adapter are adopter actions, per
`docs/ci-contract.md`. They stay unticked in `TEMP-CHECKLIST.md` with a note.
H6 chose **both** GitHub Actions and GitLab CI (`docs/decisions/0004`), so an
instantiated project commits two adapters and sets the same branch policy on each
host. Do not add `.github/`, `.gitlab-ci.yml`, `azure-pipelines.yml`,
`buildspec.yml`, or a `Jenkinsfile` here.

Because no pipeline exists in this repository, the enforcement below verify is
carried by the pre-commit hook and by the scanner being wired into `verify.sh`
itself. That is why Slice 2 matters more here than it would in a project whose
CI already runs the script.

## Done when

- Every slice's acceptance command was run on the **final** state, and the
  handoff quotes the command and its exit status — including the failure path.
- `docs/guardrails.md` levels match reality: nothing labeled `Enforced` without
  a command that fails when broken.
- `./scripts/verify.sh` exits `0` on a fresh clone with no setup.
- `conventions.md` commit rules followed: one line, no attribution.
