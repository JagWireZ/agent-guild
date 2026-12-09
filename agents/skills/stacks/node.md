# Node stack notes

Scope: commands specific to a TypeScript/Node project on Vitest, the first-project
stack recorded in `docs/decisions/0005`. Not a skill: load it only when the
project uses this stack, and put a sibling file here for another one.

## Checks

`scripts/verify.sh` discovers `package.json` scripts by name, so the label a
skill selects with `--only` is the script name.

| Check | Runs | `verify.sh --only` |
| --- | --- | --- |
| typecheck | `npm run --silent typecheck` (`tsc --noEmit`) | `typecheck` |
| test | `npm run --silent test` (`vitest run`) | `test` |
| lint | `npm run --silent lint`, only when a linter has rules | `lint` |

## Commands skills do not spell out

- Direct dependencies: `npm ls --depth=0`.
- Suite summary, uncolored so the grep matches:
  `NO_COLOR=1 npm run --silent test 2>&1 | grep -E 'Tests +[0-9]+ passed'`.
- Install approved dev dependencies: `npm install --save-dev <package>`.

## Notes

- `vitest run` is deliberate: the watch mode never exits, and a check that waits
  for input is a hung pipeline (`docs/ci-contract.md`).
- A test count read without `NO_COLOR=1` can come back empty when the runner
  thinks it has a terminal; an empty quote then reads as a finished note.
- `license-checker` is approved for `audit-dependencies` and the license gate's
  own tree is why three data licenses are on the allow-list
  (`docs/decisions/0003`).
