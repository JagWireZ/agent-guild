# Conventions

Repo-wide rules. Language-specific style guides go at the bottom once a stack is
chosen; delete what does not apply rather than leaving contradictions.

## Code

- Small, focused modules. A file should have one reason to change.
- Prefer explicit names over abbreviations; no single-letter identifiers outside
  loop indices.
- No commented-out code. Delete it; git remembers.
- Errors are handled where they can be acted on, not swallowed.

## Files and naming

- `kebab-case` for filenames, directories, and scripts.
- Tests mirror source paths: `src/foo/bar.ts` → `tests/foo/bar.test.ts`.
- Agent assets: `agents/skills/<verb-noun>.md`, `agents/prompts/<task>.md`,
  `agents/workflows/<process>.md`, `agents/roles/<role>.md`.
- Docs are lowercase except `AGENTS.md` and `README.md`, which stay uppercase by
  convention.

## Writing docs and skills

- Write for a reader with no chat history and no memory of yesterday.
- Update the file that is wrong instead of adding a second file that is also right.
- One idea per heading; if a doc needs a table of contents, split it.
- Skills state their check. A skill without a verifiable last step is a note, and
  notes belong in `docs/`.

## Commits

**One line, no authorship.** A commit message is a single Conventional Commits
subject and nothing else:

```
feat: add request validation for the upload endpoint
fix: retry transient storage errors
docs: record the decision to use SQLite
```

- No body. Rationale lives in the diff, the docs it changes, or the PR text.
- No footers or attribution: no `Co-Authored-By`, no "Generated with", no
  `Signed-off-by`, no trailers of any kind.
- Imperative mood, no trailing period, one logical change per commit.
- If the change touches a guardrail, name it in the PR text, not the message.

## Platforms and integrations

- Do not commit provider-specific config to this template: CI, hosting, issue
  templates, deploy targets. Describe the contract in `docs/`, write the adapter
  in the project built from the template.
- The only integration contract that exists today is `docs/ci-contract.md`.
- If an adapter needs a decision record, `docs/decisions/` is where it goes.

## Testing

- Every bug fix gets a regression test once a runner exists.
- Tests are deterministic: no network, no wall-clock sleeps, no shared state.
- A test that cannot fail is deleted.
- Report the command and its exit status, not just "tests pass".

## Review

- Read the diff without the description first; if the description is needed to
  understand it, the diff is wrong.
- Blocking vs. non-blocking comments are labelled.
- Unrelated cleanup is a separate change.
