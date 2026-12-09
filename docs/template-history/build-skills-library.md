# Build the skills library

> Template-construction history, not an adopter task. `H<n>` references point at
> the retired `TEMP-CHECKLIST.md` decision log and are kept as provenance.

Scope: Phase 3 of `TEMP-CHECKLIST.md` — author all eleven skills in
`agents/skills/README.md`, each run once end to end in a scratch project so it can
be marked `Active`, and tick its box in the same change. Not in scope: choosing
this template's stack (it stays neutral, `decisions/0005`), Phase 4 measurements,
or any Phase 5 release work.

Owner role: Orchestrator wrote this brief. Each skill is authored by the
Implementer, run by the role named in its catalog row, and reviewed by the
Reviewer (never the author). Human gates are named below.

## State when this brief was written

- Baseline: commit `f1fc8a2`, clean tree, branch `master`.
- `./scripts/verify.sh` exits `0`; with no stack configured it runs no project
  check and says so. `REQUIRE_TOOLING=1 ./scripts/verify.sh` exits `1` — the only
  proof this repository has that a skill taught `verify.sh` something.
- `agents/skills/` holds `README.md` and nothing else. All eleven catalog rows
  say `Planned`; the twelve boxes in `TEMP-CHECKLIST.md` Phase 3 are unticked.
- Node v22 is installed here; `gitleaks` is **not**, so a scan in this repository
  reports `skipped`. The license check exits `3` (skipped) with no dependency
  tree.
- Relevant open decisions: none — H11 (TypeScript/Node + Vitest,
  `license-checker`), H12 (all eleven, thin five as the first-project order),
  H13 (local scratch directory, synthetic data only) and H14 (measure first) are
  all answered. H13 is the one
  that blocks a run: it permits a scratch directory **outside this repository**,
  which `docs/guardrails.md` §2 only allows once you name the exact path.

## Scope decision (H12, answered)

All eleven skills are in scope for this phase: each is written **and run once** in
`$SCRATCH` before it is marked `Active`, so the library ships tested rather than
asserted. The thin five stay the sequence a first project walks through them
(`agents/skills/README.md`); the other six are authored here too, and an adopter
who does not want one deletes its file. Recorded in `TEMP-CHECKLIST.md` H12 and in
the skills catalog.

The runs happen outside the repository, so every acceptance command below is
executed in `$SCRATCH` — not here. This repository stays stack-free, and no
dependency is added to it (`decisions/0003`).

## Declared paths

The files this task may touch. This set becomes `SCOPE_PATHS` for the scope check,
and anything outside it is scope creep even when it is an improvement.

```
agents/skills/**
agents/skills/README.md
agents/prompts/build-skills-library.md
agents/prompts/README.md
TEMP-CHECKLIST.md
```

Writing under `$SCRATCH` is not a repository change and is not part of this set;
it is the H13 scratch directory the human names.

## Skill authoring rules

Every file follows the template at the bottom of `agents/skills/README.md` and
those rules, restated only where they bite here:

- One skill = one outcome = one file, named after the outcome.
- The check is the **last step** of the skill, with an exact command and the exit
  status it must produce. A skill whose last step is prose belongs in `docs/`.
- Link `docs/` for policy; do not restate `docs/guardrails.md`,
  `docs/ci-contract.md`, or a decision record.
- Catalog `Status` moves `Planned` → `Draft` when the file exists → `Active` only
  after the acceptance run below was executed and quoted.
- Write for a project, not for `$SCRATCH`. A skill says "the project you are
  working in" and never names the scratch directory, an absolute path, or a tool
  that only exists on this machine — the adopter has no `$SCRATCH`. The scratch
  directory is this brief's acceptance fixture, not part of the skill.

## Slices

One at a time, each its own commit (`type: imperative summary`, one line, no
authorship). Tick the matching `TEMP-CHECKLIST.md` box in the same change that
implements it — never before.

### Slice 1 — `bootstrap-project`

- Do: write `agents/skills/bootstrap-project.md`: copy the template into an empty
  directory, `git init`, first commit, keep the tree stack-free.
- Files: `agents/skills/bootstrap-project.md`, `agents/skills/README.md`,
  `TEMP-CHECKLIST.md`.
- Acceptance: in `$SCRATCH/proj`, following the skill verbatim, then
  `./scripts/verify.sh; echo exit=$?` → `0` (empty repository passes),
  `REQUIRE_TOOLING=1 ./scripts/verify.sh; echo exit=$?` → `1` (honest: no stack
  yet), and `git log --oneline | wc -l` → `1`.

### Slice 2 — `choose-stack`

- Do: write `agents/skills/choose-stack.md`: record the stack as an ADR with
  Context / Decision / Consequences, then fill the stack table in
  `docs/architecture.md`. H11's answer is TypeScript/Node + Vitest with
  `license-checker`; a deviation is allowed only if the ADR says why.
- Files: `agents/skills/choose-stack.md`, `agents/skills/README.md`,
  `TEMP-CHECKLIST.md`.
- Acceptance: in `$SCRATCH/proj`, the run leaves a new
  `docs/decisions/*-*.md` containing all three headings, a filled stack table in
  `docs/architecture.md`, and `./scripts/verify.sh` still exits `0`. Quote
  `grep -c '^## ' <adr>` → `3` and `ls docs/decisions/`.

### Slice 3 — `wire-verify`

- Do: write `agents/skills/wire-verify.md`: teach `scripts/verify.sh` a toolchain
  by adding the project's `lint` / `typecheck` / `test` commands, so strict mode
  can pass.
- Files: `agents/skills/wire-verify.md`, `agents/skills/README.md`,
  `TEMP-CHECKLIST.md`.
- Acceptance: in `$SCRATCH/proj`, after wiring and a passing test,
  `./scripts/verify.sh; echo exit=$?` → `0` **and**
  `REQUIRE_TOOLING=1 ./scripts/verify.sh; echo exit=$?` → `0`. Then break the
  test: both → `1`. Restore: back to `0`. A skill that cannot make strict mode
  pass did not teach `verify.sh` anything; report that instead of marking it
  `Active`.

### Slice 4 — `add-feature`

- Do: write `agents/skills/add-feature.md`: propose the declared paths, implement
  inside them, add the test that proves the behavior, run the scope check.
- Files: `agents/skills/add-feature.md`, `agents/skills/README.md`,
  `TEMP-CHECKLIST.md`.
- Acceptance: in `$SCRATCH/proj`, a scoped feature lands with a test that **fails
  before the change and passes after** (quote both runs), and
  `SCOPE_PATHS="src/ tests/" ./scripts/verify.sh; echo exit=$?` → `0`. With one
  changed file outside the declared set → `1` naming that file.

### Slice 5 — `review-diff`

- Do: write `agents/skills/review-diff.md`: cold read of the diff without its
  description, blocking vs. non-blocking labels, Reviewer never the author.
- Files: `agents/skills/review-diff.md`, `agents/skills/README.md`,
  `TEMP-CHECKLIST.md`.
- Acceptance: in `$SCRATCH/proj`, review a diff into which a deliberate defect was
  planted (a swallowed error, or a behavior change with no test): the notes
  contain a labeled `blocking:` comment naming file and line, and the diff is not
  approved. Review the defect-free diff of the same branch: no blocking comments.
  Quote both note sets.

### Slice 6 — `add-test`

- Do: write `agents/skills/add-test.md`: cover existing behavior with a test that
  can fail, naming the path convention (`src/a/b.ts` → `tests/a/b.test.ts`).
- Files: `agents/skills/add-test.md`, `agents/skills/README.md`,
  `TEMP-CHECKLIST.md`.
- Acceptance: in `$SCRATCH/proj`, the new test passes on unmodified code **and**
  fails when the behavior it covers is reverted in a scratch edit (quote both
  runs; a test that cannot fail is deleted, per `docs/conventions.md`).

### Slice 7 — `fix-bug`

- Do: write `agents/skills/fix-bug.md`: reproduce, fix, keep the regression test.
- Files: `agents/skills/fix-bug.md`, `agents/skills/README.md`,
  `TEMP-CHECKLIST.md`.
- Acceptance: in `$SCRATCH/proj`, the regression test fails on the unfixed commit
  (`git stash` the fix, quote the failure) and passes after the fix; suite and
  `./scripts/verify.sh` exit `0`.

### Slice 8 — `audit-dependencies`

- Do: write `agents/skills/audit-dependencies.md`: need, maintenance, license,
  risk per dependency, checked against the allow-list in `decisions/0003`.
- Files: `agents/skills/audit-dependencies.md`, `agents/skills/README.md`,
  `TEMP-CHECKLIST.md`.
- Acceptance: in `$SCRATCH/proj`, a verdict per installed dependency, and a
  dependency whose license is outside the allow-list flagged **by name** (plant
  one with a hand-written license field if the real tree has none). Quote the
  audit and the flagged name.

### Slice 9 — `record-decision`

- Do: write `agents/skills/record-decision.md`: the five-minute ADR — Context /
  Decision / Consequences, numbered in `docs/decisions/`, reversal cost stated.
- Files: `agents/skills/record-decision.md`, `agents/skills/README.md`,
  `TEMP-CHECKLIST.md`.
- Acceptance: in `$SCRATCH/proj`, the run leaves a new numbered file with all
  three headings, linked from wherever the decision applies. Quote
  `grep -c '^## ' <adr>` → `3` and `ls docs/decisions/`.

### Slice 10 — `prepare-release`

- Do: write `agents/skills/prepare-release.md`: release notes, rollback line,
  approval log naming the human's gate.
- Files: `agents/skills/prepare-release.md`, `agents/skills/README.md`,
  `TEMP-CHECKLIST.md`.
- Acceptance: in `$SCRATCH/proj`, the run produces notes for a verified change
  with a rollback line and an approval log; quote the artifacts. The skill
  prepares — it does not tag, push, or publish, and it stops at the gate.

### Slice 11 — `handoff`

- Do: write `agents/skills/handoff.md`: scope, state, artifact, next check — the
  closing message is the handoff (H9), nothing extra is committed.
- Files: `agents/skills/handoff.md`, `agents/skills/README.md`,
  `TEMP-CHECKLIST.md`.
- Acceptance: in `$SCRATCH/proj`, the handoff message alone lets a fresh agent
  continue the task with no chat history: it names the scope, the current state,
  the artifact, and the exact next command. Quote the message.

## Acceptance commands

Run in `$SCRATCH`, on the **final** state, after the last edit. Quote the command
and its exit status; a skipped or unrun check is reported as such.

```bash
cd "$SCRATCH/proj" && ./scripts/verify.sh; echo "exit=$?"
cd "$SCRATCH/proj" && REQUIRE_TOOLING=1 ./scripts/verify.sh; echo "exit=$?"
cd "$SCRATCH" && git -C proj log --oneline
```

And in this repository, after every slice, because the brief and the catalog are
the only things that changed here:

```bash
./scripts/verify.sh; echo "exit=$?"     # 0; no project check ran
```

## Human gates

Do not pass any of these without an explicit yes (`docs/guardrails.md` §2):

- **The scratch path** (H13). Name the exact absolute directory before Slice 1;
  guardrails §2 forbids writes outside the repository without it. Synthetic data
  only — no real user data, no production credentials.
- **Any dependency added.** H11's stack is pre-approved for the first project; a
  new package inside the scratch project is still the owner's call
  (`decisions/0003`).
- **Spend.** Set the daily cap for this run (H4); it is not stored in the
  repository, so record the value used in the task report.
- Not here, and not to be pre-empted: push, publish, and the `v0.1.0` tag belong
  to Phase 5.

## Limits

- 3 attempts per failing check, then stop and escalate with the output.
- 40 agent turns per slice, then stop and report what remains. Phase 3 is eleven
  slice-sized tasks (one per skill), not one 40-turn run.
- Do not invent a success target for time-to-first-commit or turns per task —
  H14 says measure once in Phase 4, then set them.

## Done when

- Every slice's acceptance command was run on the final state, and the handoff
  quotes the command and its exit status — including the failure path.
- No skill is `Active` in `agents/skills/README.md` without a quoted run, and no
  `TEMP-CHECKLIST.md` box is ticked before its skill exists and ran.
- This repository is still stack-free and `./scripts/verify.sh` exits `0` here.
- The final message states what was checked, what was not, and every assumption —
  including any slice that could not run without `$SCRATCH`.
