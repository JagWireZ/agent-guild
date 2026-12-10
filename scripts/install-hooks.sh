#!/usr/bin/env bash
# Opt-in: install a pre-commit hook that runs scripts/verify.sh.
# Nothing is installed automatically, and nothing is written outside .git/.
#
# Roots: PROJECT_ROOT (the environment variable wins, otherwise the parent of
# this script's folder) is the repository whose hook is written. Hook location
# and repo checks run as `git -C "$PROJECT_ROOT"`, so installing from a crew
# folder inside a host writes the host's hook. The hook runs the verify.sh that
# ships beside this script, with this PROJECT_ROOT exported.
set -uo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd -P)" || exit 1
requested_root="${PROJECT_ROOT:-$SCRIPT_DIR/..}"
PROJECT_ROOT="$(cd -- "$requested_root" >/dev/null 2>&1 && pwd -P)" || {
  printf 'error: PROJECT_ROOT is not a directory: %s\n' "$requested_root" >&2
  exit 1
}
cd "$PROJECT_ROOT" || exit 1

usage() {
  printf 'usage: %s [--force]\n\n' "$0"
  printf 'Writes .git/hooks/pre-commit so every commit runs scripts/verify.sh.\n'
  printf 'Refuses to replace a hook it did not write unless --force is given.\n'
}

force=0
case "${1:-}" in
  "") ;;
  --force) force=1 ;;
  -h | --help)
    usage
    exit 0
    ;;
  *)
    printf 'unknown argument: %s\n' "$1" >&2
    usage >&2
    exit 2
    ;;
esac

if ! git -C "$PROJECT_ROOT" rev-parse --git-dir >/dev/null 2>&1; then
  printf 'not a git repository: run this from a checkout\n' >&2
  exit 1
fi

hooks_dir="$(git -C "$PROJECT_ROOT" rev-parse --git-path hooks)" || exit 1
case "$hooks_dir" in
  /*) ;;
  *) hooks_dir="$PROJECT_ROOT/$hooks_dir" ;;
esac
hook="$hooks_dir/pre-commit"

content="$(cat <<HOOK
#!/usr/bin/env bash
# Installed by scripts/install-hooks.sh.
# Runs the single verify entry point; bypass with git commit --no-verify.
PROJECT_ROOT="$PROJECT_ROOT"
export PROJECT_ROOT
exec bash "$SCRIPT_DIR/verify.sh"
HOOK
)"

if [ -f "$hook" ] && [ "$force" -ne 1 ]; then
  if diff -q <(printf '%s\n' "$content") "$hook" >/dev/null 2>&1; then
    printf 'pre-commit hook already installed: %s\n' "$hook"
    exit 0
  fi
  printf 'refusing to overwrite an existing hook: %s\n' "$hook" >&2
  printf 're-run with --force to replace it.\n' >&2
  exit 1
fi

mkdir -p "$hooks_dir" || exit 1
printf '%s\n' "$content" >"$hook" || exit 1
chmod +x "$hook" || exit 1

printf 'installed pre-commit hook: %s\n' "$hook"
printf 'it runs: bash %s\n' "$SCRIPT_DIR/verify.sh"
