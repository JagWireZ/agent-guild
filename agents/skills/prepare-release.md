# Prepare a release

Scope: notes, a rollback line and an approval log for a verified change, ready for
the human gate. Not in scope: tagging, pushing, publishing or deploying — this
skill stops one step before all four (`docs/guardrails.md` §2).
Owner role: Release.

## Inputs

- The commit to release, and the last released tag.
- A green gate on that commit: `./scripts/verify.sh`.
- The human who will approve it.

## Steps

1. Confirm the gate on the exact commit, and quote it:

   ```bash
   git log --oneline -1
   ./scripts/verify.sh; echo "exit=$?"
   ```

   Copy the result line from that output, character for character — including the
   check count. `All 4 check(s)` from an earlier run is not this run's result: the
   count moves with whether `SCOPE_PATHS` is set. A release note that quotes a run
   nobody did is the exact failure this skill exists to prevent.

2. Collect what changed, one line per user-visible change:

   ```bash
   git log --oneline <last-tag>..HEAD
   ```

3. Write `docs/releases/<version>.md` with four sections:

   - **Changed** — one line per user-visible change, plain language.
   - **Verification** — the command that was run and its result, not "tests pass".
   - **Rollback** — the exact command and the state it returns to, e.g.
     `git revert <sha> && ./scripts/verify.sh` or the previous tag. A release with
     no rollback line is not prepared.
   - **Approval** — who, when, and what they approved. Empty until a human says
     yes; never filled in optimistically.

4. Stop at the gate. Tag, push, publish and deploy happen after approval, and the
   approval is a human's, not the release notes' implication.

## Done when

- The notes exist, with a rollback line naming a command and a target state.
- The approval log is either filled by a named human or explicitly empty.
- No tag, push, publish or deploy ran in this task — `git tag` lists nothing new.
