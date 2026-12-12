# CI contract

**The crew ships no pipeline.** Pipelines are provider-specific — GitHub
Actions, GitLab CI, Azure DevOps, AWS CodePipeline/CodeBuild, Jenkins, Buildkite,
TeamCity — and any file committed here would be wrong for most hosts and dead
weight for the rest.

What the crew owns is the *contract*: the command a pipeline must run and the
exit status it must trust. Providers are adapters, written in the host project,
never here.

## The contract

A pipeline is compliant when it does all of the following:

1. Runs the **host wrapper** `bash ./scripts/verify.sh` from the host root, on a
   **clean checkout**. Never `agent-guild/scripts/verify.sh`: the crew's copy
   resolves `PROJECT_ROOT` from its own location, so a host that calls it
   directly checks the crew folder instead of the project. Use `bash`
   explicitly: the executable bit does not survive zip exports, Windows
   checkouts, or some artifact stores.
2. Treats the **exit status as the gate**: `0` passes, anything else fails the
   build. Never parse prose.
3. Is **non-interactive**: no TTY, no prompts, no pagers, no editor launch. A
   check that waits for input is a hung pipeline.
4. Writes a **human-readable summary** to stdout that names each check and its
   outcome, so a red build is diagnosable from the log alone.
5. Requires **no secrets**. If a check needs credentials it must report
   `skipped` explicitly — a skip is not a pass, and the log must say so: every
   skipped check is also printed under `NOT PROVEN:` before the summary.
6. Assumes a **Linux x86_64 agent** with `bash` and standard POSIX tools. Windows
   agents need Git Bash or WSL; document that in the host project rather than
   rewriting the script.

Most stacks are covered by these rules without a single line of
provider-specific YAML.

## Strict mode

`scripts/verify.sh` exits `0` when a repository has no tooling configured, so a
freshly hired host passes out of the box. In a pipeline that becomes a green
check that proves nothing.

Set `REQUIRE_TOOLING=1` and that changes: when zero project checks ran, the
script prints why and exits non-zero. A pipeline sets it as soon as the project
has a stack, which is why the adapter examples below pass it through.

```bash
REQUIRE_TOOLING=1 bash ./scripts/verify.sh
```

A skipped optional scanner does not satisfy strict mode: a scan that reported
`skipped` because its binary is absent is not a project check. Strict mode also
requires at least one **test** check: lint and typecheck alone can be green in a
project where nothing works. Leaving `REQUIRE_TOOLING` unset preserves the
fresh-hire behavior (`0` with zero project checks).

## Environment switches

One table; these are the only switches the crew reads.

| Switch | Default | Effect |
| --- | --- | --- |
| `REQUIRE_TOOLING=1` | unset | A run with no project check, or with no test check, fails instead of passing |
| `REQUIRE_SCANNERS=1` | unset | A skipped `secrets` or `licenses` scanner fails, naming the check that could not run |
| `CREW_CLEAN=1` | unset | A dirty crew pin fails the `pin` check instead of warning |
| `SCOPE_PATHS="src/ tests/"` | unset | Runs the opt-in diff-scope check against those paths; unset means no path check at all |

A green run that skipped checks prints them under `NOT PROVEN:` and still exits
`0`. `REQUIRE_SCANNERS` is how a pipeline turns that gap into a failure;
`REQUIRE_TOOLING` remains the switch for "nothing about the stack ran".

## Extension point: `scripts/verify.d/`

Built-in discovery covers npm scripts, `pyproject`/`setup.cfg`, `go.mod`,
`Cargo.toml` and a `check:` target in `Makefile`. A host on `just`, `task`,
`pnpm`/`bun` scripts, `uv`/`poetry` or `deno` adds its own check as
`<host>/scripts/verify.d/<name>.sh`; nothing in the wrapper is edited.

Every `*.sh` there runs in name order (`LC_ALL=C`), after the discovered tooling
and the scanners and before the crew's own checks, with `PROJECT_ROOT` exported
and the working directory at the host root. Each file is its own check, labelled
`verify.d/<name>`, with the same exit contract as the rest:

| Status | Meaning |
| --- | --- |
| `0` | The check passed |
| `3` | Skipped: a tool it needs is absent. **Never return 0 for a missing tool** |
| anything else | Failed; the exit status is the gate |

`--list` includes the extension checks, and `--only verify.d/<name>` runs exactly
one. A name that matches nothing still exits `2`.

## Adapters (illustrative — do not commit to the crew repository)

**GitHub Actions** — `.github/workflows/verify.yml`

```yaml
on: { pull_request: {}, push: { branches: [master] } }
jobs:
  verify:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5
      - run: bash ./scripts/verify.sh
        env: { REQUIRE_TOOLING: '1' }
```

**GitLab CI** — `.gitlab-ci.yml`

```yaml
verify:
  image: ubuntu:24.04
  variables:
    REQUIRE_TOOLING: '1'
  script:
    - bash ./scripts/verify.sh
```

**Azure DevOps** — `azure-pipelines.yml`

```yaml
pool:
  vmImage: ubuntu-24.04
steps:
  - bash: bash ./scripts/verify.sh
    displayName: verify
    env: { REQUIRE_TOOLING: '1' }
```

**AWS CodePipeline** — the build stage is CodeBuild, so the adapter is a
`buildspec.yml`; CodePipeline only orchestrates stages around it.

```yaml
version: 0.2
phases:
  build:
    commands:
      - REQUIRE_TOOLING=1 bash ./scripts/verify.sh
```

**Jenkins** — `Jenkinsfile`

```groovy
pipeline {
  agent { label 'linux' }
  stages {
    stage('verify') { steps { sh 'REQUIRE_TOOLING=1 bash ./scripts/verify.sh' } }
  }
}
```

## Enforcement lives in the branch policy, not the YAML

A workflow file does not block a merge. Each provider has its own name for the
same thing — required status check, branch protection, required pipeline, branch
policy. Until that gate is on, the guardrail is *Documented*, not *Enforced*:

> The `verify` job must be a **required** check on the default branch, and direct
> pushes to the default branch must be denied.

The default branch here is `master`, kept deliberately
(`docs/decisions/0004`) — the examples match it, so do not "fix" them to `main`.
When a host uses both GitHub Actions and GitLab CI, both adapters get committed
in the host and **the same policy is set on each forge**. Two forges means two
places to forget; the contract stays single, only the enforcement is duplicated.
Neither adapter nor branch policy can exist in the crew repository.

## Decisions the host makes

Keep these out of the crew; record the choice in the host's `docs/decisions/`:

- Runtime version pinning and tool installation steps.
- Dependency caching.
- OS/arch matrix — only when the product genuinely supports multiple.
- Artifacts, coverage thresholds, test reporting.
- Separate jobs for secrets scanning, dependency review, or doc link checks.
- Timeouts, concurrency, and cost controls.

## Rules for agents

- **Never add provider-specific CI config to the crew.**
- In a host project, put the adapter in the path the provider expects,
  keep it thin — checkout, then `bash ./scripts/verify.sh` — and add the branch
  policy requirement to the project's own docs.
- Never re-implement tool discovery in YAML. If a check needs to run, `verify.sh`
  learns how to run it and every provider gets it for free.
- If a provider cannot run bash at all, say so and stop; do not fork the checks.
