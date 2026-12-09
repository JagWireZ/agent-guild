# 0005. The first project uses TypeScript/Node with Vitest

- Status: accepted
- Date: 2026-12-09

## Context

The template is language-agnostic and stays that way: `docs/architecture.md` is
the single source of truth for a stack, and it currently records none. But the
first project built from the template needs one, or `choose-stack`, `wire-verify`
and every Phase 4 dry run stay blocked.

## Decision

The first project instantiates on **TypeScript on Node with Vitest**, uses
**`license-checker`** to enforce [0003](./0003-dependency-and-license-policy.md),
and routes lint, typecheck and test through `scripts/verify.sh`'s existing
`package.json` discovery.

This is a decision for the *project instance*, not a stack for the template. No
`package.json`, no lockfile, and no toolchain lands in this repository.

## Consequences

- `verify.sh` needs no new discovery logic, so `wire-verify` proves the existing
  contract rather than extending it.
- The license check is JavaScript-only. A polyglot project needs a second
  checker, and a non-Node project needs a different one entirely.
- Skills proven under this stack are proven *for this stack*. Claiming they are
  stack-independent would need a second run, which nothing here has done.
- Choosing the popular option lowers the risk that an agent invents unusual
  patterns; it also means the template's neutrality stays untested by its own
  first adopter.
