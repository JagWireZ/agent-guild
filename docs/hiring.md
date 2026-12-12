# Hiring the crew

This page is the whole host story: what you get, how to pin it, what you own,
what to read, and how to upgrade. Decisions behind it:
[0007](./decisions/0007-crew-as-subfolder.md) (the crew is a folder) and
[0009](./decisions/0009-hiring-as-a-pinned-crew.md) (a host hires a pinned crew).

## What you get

Agent Guild is a library hired into a project you already own. It brings:

- a contract for the agent team: roles, scope, handoffs, and a definition of done,
- guardrails with named enforcement levels (`guardrails.md`),
- staffed roles with call signs (`../agents/roles/`),
- a skills library loaded on demand (`../agents/skills/`),
- one command every agent runs before saying "done", plus the checks behind it,
- an installer that writes the host-owned files once.

It does **not** bring product code, a stack, a datastore, or a CI pipeline. Those
are yours.

## Pin it

A git submodule pinned to a tag is the way to hire. The pin is the version, and
moving it is the upgrade.

```bash
cd my-project
git submodule add <repo-url> agent-guild
git -C agent-guild checkout v0.8.0
bash agent-guild/scripts/hire.sh
bash scripts/verify.sh
```

`hire.sh` writes the host-owned files once and stops: `guild.conf` and
`scripts/verify.sh` are written only when they are absent and never overwritten;
`AGENTS.md` is written from the scaffold when it is absent, and a marked block is
appended when the host already has one. It never creates `crew-local/`, never
writes inside the crew folder, makes no commit and needs no network. `--dry-run`
prints every file and change and writes nothing.

Commit `.gitmodules`, the `agent-guild` gitlink, `scripts/verify.sh`,
`AGENTS.md` and `guild.conf` together: a host that records the pointer without the
wrapper and the contract fails its first `verify.sh` run.

### Without submodules

```bash
git clone --depth 1 <repo-url> /tmp/agent-guild
rm -rf /tmp/agent-guild/.git
cp -R /tmp/agent-guild my-project/agent-guild
bash my-project/agent-guild/scripts/hire.sh
```

A copy is ordinary host content: there is no pointer to move. Upgrade by
replacing the folder from a tagged checkout and following the changelog entry,
then re-running `bash scripts/verify.sh`. Keep local changes in `crew-local/`.

### Manual equivalent

A host that will not run a script can do the same four steps by hand:

```bash
git submodule add <repo-url> agent-guild
mkdir -p scripts
cp agent-guild/agents/templates/verify.host.sh scripts/verify.sh
cp agent-guild/agents/templates/AGENTS.host.md AGENTS.md   # rewrite every <project>
$EDITOR guild.conf                                        # schema: crew-config.md
bash scripts/verify.sh
```

The installer exists because a hand-written roster can disagree with the pin, and
three known files are exactly the kind of thing a script gets right and a human
copies wrongly.

### Legacy forms

Cloning the repository *inside* the host (`git clone <repo-url> agent-guild`)
records an embedded repository, which looks like a submodule without being one; it
is no longer documented. `0.1.0`'s copy-the-whole-tree model is retired
([0009](./decisions/0009-hiring-as-a-pinned-crew.md)). A host that already did
either keeps working; the changelog says what moving forward involves.

### A project inside a larger repository

`hire.sh` writes only at a git worktree root: `PROJECT_ROOT` must be the top of a
repository, not a subdirectory of a monorepo. The check is deliberate — writing
`AGENTS.md`, `guild.conf` and `scripts/verify.sh` from a non-toplevel root drops
them where neither the wrapper nor the pipeline looks — so it is not relaxed.
Two routes for a nested project:

- **Hire at the repository root.** The crew sits beside the project subtree
  (`repo/agent-guild/`), and `layout=` in `guild.conf` names the folders you want
  enforced. The contract then covers the whole repository, which is right when
  the same agents work across it.
- **Hire in a worktree of the project's own repository.** When the project is its
  own repository that happens to live inside a larger folder:

  ```bash
  git worktree add ../app-hire chore/hire-crew
  cp -R agent-guild ../app-hire/agent-guild   # when the crew is untracked here
  PROJECT_ROOT=../app-hire bash ../app-hire/agent-guild/scripts/hire.sh
  ```

  Commit the written files from that worktree. A project with no repository of
  its own needs one first: the crew does not write host files from a
  subdirectory.

## What you own, what is vendor content

This table is the canonical one: every other page carries a summary and links
here. A path is owned by whoever must edit it; vendor content is read-only for
the host, and an upgrade replaces it.

| Path | Owner | Rule |
| --- | --- | --- |
| `AGENTS.md` | you | The only contract an agent loads here. Rewrite the project-specific parts. |
| `guild.conf` | you | The roster. Edit roles, skills, layout and limits; schema in [`crew-config.md`](./crew-config.md). |
| `scripts/verify.sh` | you | The wrapper. Keep it thin; your own checks go in `scripts/verify.d/`, not here. |
| `scripts/verify.d/` | you | Optional checks of your own, one `*.sh` per check, name-ordered. Exit `3` when a tool is absent, never `0`. |
| `agent-guild/` | vendor | Read it; prefer the overlay over an edit. A local edit is a fork, lost on the next pin move, and `PROJECT_ROOT="$PWD" bash agent-guild/scripts/check-pin.sh` shows it. |
| `crew-local/` | you | Optional overlay at crew-relative paths. A name in both resolves to the overlay. |
| `agent-guild/.crew/` | you | Task scratch: briefs, test reports, review notes, git-ignored and never committed. Lost on a clone; durable decisions go in `docs/decisions/`. |
| `docs/` | you | Project facts, decisions and architecture belong here. |

Prefer the overlay to editing the crew folder, including to "fix" a role or a
skill for your project: put the file in `crew-local/agents/roles/` or
`crew-local/agents/skills/`, name it in `guild.conf`, and the overlay wins. A
local edit is a fork rather than an upgrade — the content and `crew_version` can
then disagree — and the `pin` check in `verify.sh` reports it. If the crew itself
is wrong, see [`contributing.md`](./contributing.md).

## What to read first

Two trees, two jobs. Read the host's files for facts about this project, and the
crew's for how the team works.

| Question | File |
| --- | --- |
| What is this project, and what may an agent touch? | `AGENTS.md` (host root) |
| Who is staffed, with which skills and limits? | `guild.conf` (host root) |
| What is our stack, and how do the pieces fit? | the host's `docs/architecture.md` |
| What commands run the checks? | the host's `docs/` and `package.json`/`pyproject.toml`/`Makefile` |
| How does my harness load the contract and pass the brief? | [`harness-interop.md`](./harness-interop.md) |
| What decisions has this project made? | the host's `docs/decisions/` |
| Why does this project exist, and how is it built? | the host's `docs/`, not the crew's |
| What may agents never do, and how is that enforced? | `agent-guild/docs/guardrails.md` |
| What does each role own and hand off? | `agent-guild/agents/roles/` and `agent-guild/docs/meet-the-team.md` |
| Which skill applies to this task? | `agent-guild/agents/skills/` (the Captain names it in the brief) |
| What must the pipeline do? | `agent-guild/docs/ci-contract.md` |
| How do we upgrade, and what may change? | this page, and [`compatibility.md`](./compatibility.md) |
| How do we report a crew bug? | [`contributing.md`](./contributing.md) |
| How was the crew itself built? | `agent-guild/docs/template-history/` — crew-internal; hosts do not need it |

`docs/template-history/`, `.template-version` and `agents/templates/` are crew
names kept for compatibility (policy: [`compatibility.md`](./compatibility.md)).
`docs/template-history/` is crew-internal history:
a host never reads it and never edits it, and it stays in place when the pin
moves (it is vendor content, so pruning it only makes the next move dirty).
`.template-version` is crew-internal too; `crew_version` in `guild.conf` is the
version a host acts on. `agents/templates/` is installer input — the scaffold
`hire.sh` copies once.

## After the crew is in place

1. Keep project facts in your own `docs/`, never in the crew folder. Task
   scratch goes in `agent-guild/.crew/tasks/<task>/`; it is git-ignored and
   never committed.
2. Add format/lint/typecheck/test commands to your tooling, then set
   `REQUIRE_TOOLING=1` in the pipeline so a green build cannot mean "nothing ran".
   For a toolchain the crew does not discover (`just`, `task`, `pnpm` scripts,
   `uv`/`poetry`, `deno`), add the check as `scripts/verify.d/<name>.sh` instead
   of editing the wrapper; exit `3` when its tool is absent, never `0`. Set
   `REQUIRE_SCANNERS=1` too when a skipped secrets or license scan must fail.
   `bash scripts/verify.sh --list` shows what the crew discovered, extension
   checks included.
3. Optionally install the pre-commit hook: `PROJECT_ROOT="$PWD" bash
   agent-guild/scripts/install-hooks.sh`. Nothing is installed automatically, and
   `git commit --no-verify` bypasses it.
4. Add your top-level folders as they appear. By default the docs check requires
   the paths named in `AGENTS.md` to exist and prints a notice for an unlisted
   top-level folder; set `layout=src tests` in `guild.conf` when you want every
   top-level folder enforced (schema: [`crew-config.md`](./crew-config.md)).

## Upgrading

```bash
VERSION=vX.Y.Z                    # the tag you are moving to
git -C agent-guild fetch --tags
git -C agent-guild checkout "$VERSION"
$EDITOR guild.conf                # crew_version must match the new pin
bash scripts/verify.sh
git add .gitmodules agent-guild guild.conf
git commit -m "chore: move the crew pin to $VERSION"
```

`PROJECT_ROOT="$PWD" bash agent-guild/scripts/check-pin.sh` answers the other
question: whether the folder is still the clean copy the pin claims. It prints the tag, names the
changed paths when there are any, and exits `1` for a dirty folder only when
`CREW_CLEAN=1` — the default verdict is a warning, because a deliberate fork is
the host's call, not a build failure.

Read [`CHANGELOG.md`](../CHANGELOG.md) for what the new version expects of
host-owned files. A `crew_version` that disagrees with the crew folder's
`.template-version` fails the `crew` check; it is not a warning. What a minor
version may change, and what support to expect: [`compatibility.md`](./compatibility.md).
