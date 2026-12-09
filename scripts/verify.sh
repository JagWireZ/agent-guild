#!/usr/bin/env bash
# Single entry point for "is this repository healthy?".
# Discovers configured tooling and runs what exists. Exits non-zero on failure.
set -uo pipefail

cd "$(dirname "$0")/.." || exit 1

ran=0
failed=0
tooling=0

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

# Project tooling checks (lint/typecheck/test). Only these satisfy
# REQUIRE_TOOLING=1: an opt-in check the task chose, or a scanner that was
# skipped, does not prove the project was verified.
run_project() {
  tooling=$((tooling + 1))
  run "$@"
}

has_npm_script() {
  [ -f package.json ] || return 1
  node -e "process.exit(require('./package.json').scripts?.['$1'] ? 0 : 1)" 2>/dev/null
}

# Node / TypeScript
if has_npm_script lint; then run_project "lint" npm run --silent lint; fi
if has_npm_script typecheck; then run_project "typecheck" npm run --silent typecheck; fi
if has_npm_script test; then run_project "test" npm run --silent test; fi

# Python
if [ -f pyproject.toml ] || [ -f setup.cfg ]; then
  if command -v ruff >/dev/null 2>&1; then run_project "ruff" ruff check .; fi
  if command -v mypy >/dev/null 2>&1; then run_project "mypy" mypy .; fi
  if command -v pytest >/dev/null 2>&1; then run_project "pytest" pytest -q; fi
fi

# Go
if [ -f go.mod ]; then
  run_project "go vet" go vet ./...
  run_project "go test" go test ./...
fi

# Rust
if [ -f Cargo.toml ]; then
  run_project "cargo test" cargo test --quiet
fi

# Makefile as a fallback contract
if [ -f Makefile ] && grep -qE '^check:' Makefile; then
  run_project "make check" make check
fi

# Secret scanning (docs/decisions/0002): preinstalled gitleaks only. A build
# never fetches a third-party binary, and an absent binary is "skipped",
# never "pass". A skip is not a clean result.
printf '\n==> secrets (gitleaks)\n'
if command -v gitleaks >/dev/null 2>&1; then
  ran=$((ran + 1))
  if gitleaks detect --no-git --source . --redact; then
    printf '    ok\n'
  else
    printf '    FAILED\n'
    failed=1
  fi
else
  printf '    skipped (gitleaks not installed; install it locally to enable)\n'
fi

# Dependency licenses (docs/decisions/0003): allow-list over installed
# dependencies. Exit 3 means nothing could be inspected, which is a skip.
printf '\n==> licenses\n'
scripts/check-licenses.sh
licenses=$?
case "$licenses" in
  0)
    ran=$((ran + 1))
    printf '    ok\n'
    ;;
  3) printf '    skipped\n' ;;
  *)
    ran=$((ran + 1))
    printf '    FAILED\n'
    failed=1
    ;;
esac

# Diff scope (opt-in, H5): SCOPE_PATHS is a space-separated list of allowed
# paths or globs. Unset means nothing is checked; it is never called Enforced.
if [ -n "${SCOPE_PATHS:-}" ]; then
  read -r -a scope_paths <<<"$SCOPE_PATHS"
  run "scope (SCOPE_PATHS)" scripts/check-scope.sh "${scope_paths[@]}"
fi

if [ "$tooling" -eq 0 ] && [ "${REQUIRE_TOOLING:-0}" = "1" ]; then
  printf '\nREQUIRE_TOOLING=1 but no project check ran.\n'
  printf 'Configure lint/typecheck/test and wire them into this script (see\n'
  printf 'AGENTS.md), or leave REQUIRE_TOOLING unset to allow an empty repository.\n'
  exit 1
fi

if [ "$ran" -eq 0 ]; then
  printf '\nNo tooling configured yet. Add lint/typecheck/test commands and wire them\n'
  printf 'into this script (see AGENTS.md). Treating as a pass for a fresh repo.\n'
  exit 0
fi

if [ "$failed" -ne 0 ]; then
  printf '\n%d of %d check(s) failed.\n' "$failed" "$ran"
  exit 1
fi

printf '\nAll %d check(s) passed.\n' "$ran"
