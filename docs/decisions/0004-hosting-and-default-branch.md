# 0004. Hosting on GitHub and GitLab; default branch stays `master`

- Status: accepted
- Date: 2026-12-09

## Context

The template vendors no pipeline on purpose (`docs/ci-contract.md`): provider
config committed here would be wrong for most adopters. But a template with no
host has no required check either, and "enforced" quietly means "enforced when
someone remembers to run it".

Both GitHub and GitLab are in use, so a single-host assumption would be wrong
within the first project. The branch name is not cosmetic: it appears in CI
triggers, protection rules, and the base ref the diff-scope check diffs against.

## Decision

1. Adopters host on **GitHub Actions and/or GitLab CI**, committing a thin
   adapter per host: checkout, then `bash ./scripts/verify.sh`.
2. The **required-check and no-direct-push policy is applied on every host that
   can merge to the default branch** — two forges means two policies.
3. The default branch stays **`master`**. It is the existing name, the rename
   would buy nothing with zero adopters, and a wrong name here would silently
   break the scope check's base ref.

## Consequences

- Two hosts means two places to forget. A green check on GitHub says nothing
  about a merge path that only exists on GitLab.
- The contract stays single, so provider drift cannot change what "green" means.
  Only the policy enforcement is duplicated.
- Adopters copying the Actions example must not "fix" `master` to `main`; the
  example matches this repository on purpose.
- Neither adapter nor branch policy can be completed in this repository. Both
  stay unticked in `TEMP-CHECKLIST.md` as adopter actions, and no dry run here
  can prove them.
