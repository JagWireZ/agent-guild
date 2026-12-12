# Releasing

Scope: how a version is prepared, tagged and smoke-tested. Not in scope: what a
version may contain (`compatibility.md`) or how a host upgrades (`hiring.md`).

The crew is a static library: a release is a tag on a commit, never a published
artifact or a service. The human owner performs the tag and the push
(`docs/guardrails.md` §2); an agent prepares the commit and never creates or
moves a tag.

## Pre-tag gate

On a clean tree, on the exact commit that will be tagged:

```bash
bash scripts/verify.sh; echo exit=$?
bash scripts/selftest.sh; echo exit=$?
```

Both must exit 0. Then check the release itself:

- `CHANGELOG.md` has a dated entry for it, with **Upgrade notes** naming every
  host-owned file a host must edit. There is no version file to bump: the tag
  is the only place a version is recorded.
- The quickstarts in `README.md` and `docs/hiring.md` check out the latest tag
  through `git describe --tags`, so the release needs no edit there.
- No page names a released tag: the tag is the only place a release version
  appears, so nothing can go stale and nothing can point at a tag that does not
  exist yet. No note tells a host to edit the crew folder.

## Tag rules

- Annotated tag on the green commit, named for the release:
  `git tag -a <version> -m "<version>"`.
- A tag is never moved and never deleted. A mistake is fixed in the next patch
  release, forward.
- `git push origin master` and `git push origin <version>` are the owner's
  actions. Until they run, the tag exists on one machine only, and `git ls-remote
  --tags origin` does not list it.

## Post-tag smoke test

From a fresh clone, in a temporary directory:

```bash
git clone <repo-url> /tmp/agent-guild-check
git -C /tmp/agent-guild-check checkout \
  "$(git -C /tmp/agent-guild-check describe --tags --abbrev=0)"
mkdir /tmp/check-host && cd /tmp/check-host && git init
cp -R /tmp/agent-guild-check agent-guild
bash agent-guild/scripts/hire.sh
bash scripts/verify.sh; echo exit=$?
```

This is the path a first-time host takes, and every release so far was checked
this way: the tag checks out, hire writes the three host files, and the
gate is green on a host with no stack. If it fails, fix forward in a patch
release; do not retag.

## Stale pins

There is no telemetry: the crew cannot learn which host still runs an old tag.
The supported version is the latest tag, so a stale pin is learned from a bug
report or a changelog question, and the answer is always the same — move the pin
and read the entry for every version crossed. That is the honest limit of a
static library, and it is why each entry is written for the host rather than for
the project's own history.
