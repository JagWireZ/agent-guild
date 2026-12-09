# Template history

Artifacts from building **this template**, not tasks for a project built from
it. An adopter can delete this directory in one step; nothing in the live tree
depends on it.

- [`make-guardrails-enforced.md`](./make-guardrails-enforced.md) — the Phase 1
  work order that added strict mode, the pre-commit hook, diff scope, secret
  scanning and the license allow-list.
- [`build-skills-library.md`](./build-skills-library.md) — the Phase 3 work
  order that authored and ran the eleven skills.
- [`validation.md`](./validation.md) — the recorded end-to-end dry runs, kept
  because the checklist file that held them is temporary.

`H<n>` references inside these files point at rows of the retired
`TEMP-CHECKLIST.md` decision log and are preserved as provenance, which is why
`scripts/check-docs.sh` does not treat them as live references.
