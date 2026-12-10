<!-- crew-skill
owner: orchestrator
stacks: any
-->

# Bootstrap a project from the template

Scope: turn a copy of this template into an empty project with its own history and
no stack chosen yet. Not in scope: choosing the stack (`choose-stack`), writing
the first feature (`add-feature`), or removing template-only docs — the upgrade
path does that, not your hands.
Owner role: Orchestrator.

## Inputs

- The template at a known commit, either a local path or a URL.
- An empty parent directory. Synthetic content only; no real data, no credentials.
- `git` on `PATH` with an identity configured — `git config user.email` must
  print something, or step 3 fails with `Author identity unknown`. The local route
  needs no network and no package manager.

## Steps

1. Copy the template into `proj` without its history:

   ```bash
   mkdir -p proj && git -C <path-to-template> archive HEAD | tar -x -C proj
   ```

   Adopting by URL instead:

   ```bash
   git clone --depth 1 <template-url> proj && rm -rf proj/.git
   ```

2. Start history on the default branch this template expects. `docs/decisions/0004`
   keeps `master`; do not "fix" it to `main`:

   ```bash
   cd proj && git init -b master
   ```

3. Commit the template as it arrives — one line, no authorship
   (`docs/conventions.md`):

   ```bash
   git add -A && git commit -m "chore: bootstrap from agent-guild"
   ```

4. Stay stack-free. Do not add `package.json`, `pyproject.toml`, a lockfile, a
   `Makefile`, or `.github/` in this step. `docs/architecture.md` is the stack's
   only home, and it is empty on purpose (`docs/decisions/0005`).

5. Delete nothing else. `docs/template-history/` (which now holds the retired
   decision log) is the template's record; nothing in the live tree links to it,
   and the README names the one-step removal for an adopter who does not want
   it. Removing it here makes the next upgrade a merge conflict for no gain.

## Done when

- `./scripts/verify.sh` exits `0` with zero failures, and its summary line names
  every skipped check (`passed N, skipped M, failed 0`).
- `REQUIRE_TOOLING=1 ./scripts/verify.sh` exits `1` — honest, because there is no
  tooling to require yet. If it exits `0`, something stack-shaped came across in
  step 1.
- `git log --oneline | wc -l` prints `1`.
- `git status --porcelain` prints nothing.
