# Harness interop

Scope: how a host's agent harness loads the crew's contract and reports a run.
Not in scope: harness configuration files (the crew ships none), model choice, or
a provider pipeline (`ci-contract.md`).

## The one rule

The crew ships no harness file: no `CLAUDE.md`, no `.cursor/rules/`, no
`GEMINI.md`, no settings file. If a harness does not load `AGENTS.md` itself, the
**host** copies or links it into the file that harness reads. One contract, one
owner: an upgrade of the crew never rewrites a harness setting, and a host that
switches harness keeps the same contract.

The three things every run needs are the same in every row below: `AGENTS.md` at
the host root (the contract), `guild.conf` (the roster), and the task brief at
`agent-guild/.crew/tasks/<task>/brief.md`.

## Harness families

| Harness | File it loads | Passing the brief | Counting turns | Read-only Inspector |
| --- | --- | --- | --- | --- |
| Claude Code | `CLAUDE.md` at the root; newer versions may also read `AGENTS.md` | Name the brief path in the first message: "read `agent-guild/.crew/tasks/<task>/brief.md`" | One user message with the role's answer is one turn; `/clear` between roles | A fresh session started with the read-only permission mode — no edit or write tool |
| Cursor | A project rule (`.cursor/rules/`, or the rules field in settings); `AGENTS.md` is not read in every version | Put the brief path and the acceptance command in the chat or the project rule | One submitted message is one turn; a new chat per role | Ask mode, or a rule that denies edits, in a separate chat |
| Codex (CLI) | `AGENTS.md` at the repository root | Name the brief path in the first prompt; it is read with the same repository access | One prompt with the final answer is one turn; a new session per role | Start the session with the read-only sandbox, so the worktree cannot be written |
| Gemini CLI | `GEMINI.md` (the context file name is a CLI setting) | Point the context file at a copy or symlink of `AGENTS.md`, then name the brief in the prompt | One prompt with the final answer is one turn | Run with the sandbox enabled, in a separate session |
| Custom loop | Whatever the driver injects | Inject `AGENTS.md`, `guild.conf` and the brief path; nothing else is required | The driver counts: one model call that ends in an answer | Give the Inspector a tool set with no write or shell tool |

Names and modes change between versions, so check what the harness loads before
relying on the row. The requirement does not change: the contract is reachable,
the brief path is named, and the Inspector cannot write.

## If the harness only reads its own file

Copy or link once, in the host — never in the crew folder:

```bash
ln -s AGENTS.md CLAUDE.md          # Claude Code: one source of truth
cp AGENTS.md GEMINI.md             # or point the CLI's context file setting at AGENTS.md
```

A symlink is the better default: `AGENTS.md` stays the file the host edits, and
`verify.sh` does not care which harness reads it. Commit the link (or the copy)
with the host's own files; it belongs to the host.

## Passing the brief

Every handoff is a file, never a pasted conversation (`docs/guardrails.md` §6):

1. The Captain writes `agent-guild/.crew/tasks/<task>/brief.md`.
2. The human starts the next role's session and names that path plus the
   acceptance command.
3. The role writes `test-report.md` or `review.md` in the same folder and runs
   `bash agent-guild/scripts/check-handoff.sh` on it before handing off.

`.crew/` is git-ignored scratch: it survives context loss on one machine, not a
clone. A decision that must survive goes to the host's `docs/decisions/`.

## Counting turns

The 40-turn cap (`docs/guardrails.md` §8) is the human's count, not the
harness's: no harness reports "turns per task" in a form the crew can read. Count
one turn as one user message with the role's answer, reset the count when the
role changes, and record it in the task report. A harness with a visible message
history makes this a glance; one without it needs the human to keep the count.
The crew never claims the cap is enforced.

## What the crew does not do

- It does not write or update `CLAUDE.md`, `GEMINI.md`, `.cursor/rules/` or any
  settings file.
- It does not depend on a model, a permission mode, or a slash command.
- It does not parse a transcript. A claim about a run comes from the report, and
  the report's slots are checked by `scripts/check-handoff.sh`.
