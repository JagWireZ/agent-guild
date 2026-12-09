#!/usr/bin/env bash
# Single entry point for "is this repository healthy?".
# Discovers configured tooling and runs what exists. Exits non-zero on failure.
set -uo pipefail

cd "$(dirname "$0")/.." || exit 1

ran=0
failed=0

run() {
  local label="$1"
  shift
  printf '\n==> %s\n' "$label"
  if "$@"; then
    printf '    ok\n'
  else
    printf '    FAILED\n'
    failed=1
  fi
  ran=$((ran + 1))
}

has_npm_script() {
  [ -f package.json ] || return 1
  node -e "process.exit(require('./package.json').scripts?.['$1'] ? 0 : 1)" 2>/dev/null
}

# Node / TypeScript
if has_npm_script lint; then run "lint" npm run --silent lint; fi
if has_npm_script typecheck; then run "typecheck" npm run --silent typecheck; fi
if has_npm_script test; then run "test" npm run --silent test; fi

# Python
if [ -f pyproject.toml ] || [ -f setup.cfg ]; then
  if command -v ruff >/dev/null 2>&1; then run "ruff" ruff check .; fi
  if command -v mypy >/dev/null 2>&1; then run "mypy" mypy .; fi
  if command -v pytest >/dev/null 2>&1; then run "pytest" pytest -q; fi
fi

# Go
if [ -f go.mod ]; then
  run "go vet" go vet ./...
  run "go test" go test ./...
fi

# Rust
if [ -f Cargo.toml ]; then
  run "cargo test" cargo test --quiet
fi

# Makefile as a fallback contract
if [ -f Makefile ] && grep -qE '^check:' Makefile; then
  run "make check" make check
fi

if [ "$ran" -eq 0 ]; then
  if [ "${REQUIRE_TOOLING:-0}" = "1" ]; then
    printf '\nREQUIRE_TOOLING=1 but no project check ran.\n'
    printf 'Configure lint/typecheck/test and wire them into this script (see\n'
    printf 'AGENTS.md), or leave REQUIRE_TOOLING unset to allow an empty repository.\n'
    exit 1
  fi
  printf '\nNo tooling configured yet. Add lint/typecheck/test commands and wire them\n'
  printf 'into this script (see AGENTS.md). Treating as a pass for a fresh repo.\n'
  exit 0
fi

if [ "$failed" -ne 0 ]; then
  printf '\n%d of %d check(s) failed.\n' "$failed" "$ran"
  exit 1
fi

printf '\nAll %d check(s) passed.\n' "$ran"
