# tests/

Tests mirror the `src/` layout. When a module at `src/foo/bar.ts` gains tests,
they go in `tests/foo/bar.test.ts`. Subdirectories:

- `unit/` — pure logic, no I/O.
- `integration/` — multiple modules together, still no external network.
- `e2e/` — full stack, only for critical paths.

No runner is configured yet. When you add one, wire it into `scripts/verify.sh`
that same change — a test command nobody runs is not coverage.

Test reports belong to the Gauntlet role (`agents/roles/`): the command run, its
exit status, and anything that could not run.
