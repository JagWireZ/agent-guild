#!/usr/bin/env bash
# Opt-in: install a pre-commit hook that runs scripts/verify.sh.
# Nothing is installed automatically, and nothing is written outside .git/.
set -uo pipefail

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

cd "$(dirname "$0")/.." || exit 1

if ! git rev-parse --git-dir >/dev/null 2>&1; then
  printf 'not a git repository: run this from a checkout\n' >&2
  exit 1
fi

hooks_dir="$(git rev-parse --git-path hooks)"
hook="$hooks_dir/pre-commit"

content='#!/usr/bin/env bash
# Installed by scripts/install-hooks.sh.
# Runs the single verify entry point; bypass with git commit --no-verify.
exec bash "$(git rev-parse --show-toplevel)/scripts/verify.sh"'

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
printf 'it runs: bash ./scripts/verify.sh\n'
