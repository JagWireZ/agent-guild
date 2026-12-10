#!/usr/bin/env bash
# Regression tests for the repository's own checks. Each case runs against a
# throwaway copy, so the working tree is never modified.
#
# This is not a project check: REQUIRE_TOOLING=1 still means "the adopter's
# stack was verified", not "the template's scripts pass".
#
# Roots: PROJECT_ROOT (the environment variable wins, otherwise the parent of
# this script's folder) is where the fixtures run; SCRIPT_DIR is where this
# script and the checks it copies live, so the same file works from a host that
# keeps the crew in a subfolder. Fixture git calls use `git -C <fixture>`.
set -uo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd -P)" || exit 1
root="$(cd -- "$SCRIPT_DIR/.." >/dev/null 2>&1 && pwd -P)" || exit 1
PROJECT_ROOT="${PROJECT_ROOT:-$root}"
cd "$PROJECT_ROOT" || exit 1
# Fixtures are self-contained: each one resolves its own root from its own
# script location, so a host root or mode inherited from the caller must not
# reach them (verify.sh exports both before it runs this file).
unset PROJECT_ROOT
unset CREW_MODE
work="$(mktemp -d "${TMPDIR:-/tmp}/agents-on-deck-selftest.XXXXXX")" || {
  printf 'selftest: could not create a temporary directory\n' >&2
  exit 1
}
trap 'rm -rf "$work"' EXIT

pass=0
fail=0
skip=0

ok() { pass=$((pass + 1)); printf 'ok   %s\n' "$1"; }
no() { fail=$((fail + 1)); printf 'FAIL %s\n' "$1"; }
skipped() { skip=$((skip + 1)); printf 'skip %s\n' "$1"; }
dump() { printf '%s\n' "$1" | sed 's/^/     | /'; }

expect_exit() {
  local name="$1" want="$2" got="$3"
  if [ "$want" -eq "$got" ]; then
    ok "$name"
  else
    no "$name (expected exit $want, got $got)"
    [ -n "${4:-}" ] && dump "$4"
  fi
}

expect_contains() {
  local name="$1" pattern="$2" text="$3"
  if printf '%s\n' "$text" | grep -qE "$pattern"; then
    ok "$name"
  else
    no "$name (no match for /$pattern/)"
    dump "$text"
  fi
}

expect_not_contains() {
  local name="$1" pattern="$2" text="$3"
  if printf '%s\n' "$text" | grep -qE "$pattern"; then
    no "$name (unexpected match for /$pattern/)"
    dump "$text"
  else
    ok "$name"
  fi
}

make_fixture() {
  local dir="$1"
  mkdir -p "$dir/scripts"
  cp "$root/scripts/verify.sh" "$root/scripts/check-licenses.sh" \
    "$root/scripts/check-scope.sh" "$dir/scripts/"
  chmod +x "$dir/scripts/"*.sh
  git -C "$dir" init -q -b master
  git -C "$dir" config user.email selftest@example.invalid
  git -C "$dir" config user.name selftest
}

license_case() {
  local name="$1" expr="$2" want="$3" dir out rc
  dir="$work/lic-$name"
  mkdir -p "$dir/scripts" "$dir/node_modules/fake-pkg"
  cp "$root/scripts/check-licenses.sh" "$dir/scripts/"
  printf '{"name":"fake-pkg","version":"1.0.0","license":"%s"}' "$expr" \
    >"$dir/node_modules/fake-pkg/package.json"
  out="$(cd "$dir" && bash scripts/check-licenses.sh 2>&1)"
  rc=$?
  expect_exit "license: $expr -> $want" "$want" "$rc" "$out"
}

printf 'selftest: verifies against copies in %s\n' "$work"

# Fresh copy and strict mode -------------------------------------------------
d="$work/fresh"
make_fixture "$d"
out="$(cd "$d" && bash scripts/verify.sh 2>&1)"
rc=$?
expect_exit "fresh copy passes with no setup" 0 "$rc" "$out"
expect_contains "fresh copy says no project check ran" 'No project check ran' "$out"
out="$(cd "$d" && REQUIRE_TOOLING=1 bash scripts/verify.sh 2>&1)"
rc=$?
expect_exit "strict mode refuses an empty repository" 1 "$rc" "$out"

# Scope ---------------------------------------------------------------------
d="$work/scope-in"
make_fixture "$d"
mkdir -p "$d/src"
printf 'a\n' >"$d/src/a.txt"
git -C "$d" add -A && git -C "$d" commit -qm base
printf 'b\n' >"$d/src/b.txt"
out="$(cd "$d" && SCOPE_PATHS="src/" bash scripts/verify.sh 2>&1)"
rc=$?
expect_exit "scope: a change inside the allowed paths passes" 0 "$rc" "$out"
expect_contains "summary counts the skipped checks" 'skipped [0-9]+, failed 0' "$out"
expect_not_contains "summary never says all passed when a check was skipped" \
  'All [0-9]+ check\(s\) passed' "$out"

printf 'x\n' >"$d/notes.txt"
out="$(cd "$d" && SCOPE_PATHS="src/" bash scripts/verify.sh --only scope 2>&1)"
rc=$?
expect_exit "scope: an outside file fails even when only scope runs" 1 "$rc" "$out"
expect_contains "scope names the offending file" 'notes\.txt' "$out"

out="$(cd "$d" && bash scripts/verify.sh --only no-such-check 2>&1)"
rc=$?
expect_exit "an unknown --only name fails instead of passing" 2 "$rc" "$out"

d="$work/scope-clean"
make_fixture "$d"
mkdir -p "$d/src"
printf 'a\n' >"$d/src/a.txt"
git -C "$d" add -A && git -C "$d" commit -qm base
out="$(cd "$d" && SCOPE_PATHS="src/" bash scripts/check-scope.sh src/ 2>&1)"
rc=$?
expect_exit "scope: a clean tree at the base fails loudly" 1 "$rc" "$out"
expect_contains "scope explains why it cannot compare" 'nothing to compare' "$out"

d="$work/scope-unicode"
make_fixture "$d"
mkdir -p "$d/src"
printf 'a\n' >"$d/src/a.txt"
git -C "$d" add -A && git -C "$d" commit -qm base
printf 'b\n' >"$d/src/café x.txt"
out="$(cd "$d" && SCOPE_PATHS="src/" bash scripts/check-scope.sh src/ 2>&1)"
rc=$?
expect_exit "scope: a non-ASCII path inside src/ is allowed" 0 "$rc" "$out"

# License expressions -------------------------------------------------------
if command -v node >/dev/null 2>&1; then
  license_case and-copyleft-first "MIT AND GPL-3.0" 1
  license_case and-copyleft-last "GPL-3.0 AND MIT" 1
  license_case and-three "MIT AND ISC AND GPL-3.0" 1
  license_case paren-and "(MIT OR Apache-2.0) AND GPL-3.0" 1
  license_case or-choice "GPL-3.0 OR MIT" 0
  license_case single-copyleft "GPL-3.0-only" 1
  license_case with-exception "Apache-2.0 WITH LLVM-exception" 0
  license_case single-permissive "MIT" 0
else
  skipped "license expression cases (node not installed)"
fi

# Hook and check selection ---------------------------------------------------
if command -v npm >/dev/null 2>&1 && command -v node >/dev/null 2>&1; then
  d="$work/hook"
  make_fixture "$d"
  cp "$root/scripts/install-hooks.sh" "$d/scripts/"
  cat >"$d/package.json" <<'JSON'
{"name":"selftest-fixture","version":"1.0.0","private":true,"scripts":{"test":"node -e \"process.exit(1)\""}}
JSON
  printf 'node_modules/\n' >"$d/.gitignore"
  git -C "$d" add -A >/dev/null 2>&1
  git -C "$d" commit -qm base >/dev/null 2>&1
  (cd "$d" && bash scripts/install-hooks.sh >/dev/null 2>&1)

  out="$(cd "$d" && bash scripts/verify.sh --list 2>&1)"
  rc=$?
  expect_exit "--list exits 0" 0 "$rc" "$out"
  expect_contains "--list names the test check" '^test$' "$out"

  out="$(cd "$d" && bash scripts/verify.sh --only test 2>&1)"
  rc=$?
  expect_exit "--only test runs one check and keeps its exit status" 1 "$rc" "$out"

  printf 'x\n' >"$d/file.txt"
  git -C "$d" add -A >/dev/null 2>&1
  git -C "$d" commit -qm "should be blocked" >/dev/null 2>&1
  rc=$?
  if [ "$rc" -ne 0 ]; then
    ok "pre-commit hook blocks a commit whose checks fail"
  else
    no "pre-commit hook blocks a commit whose checks fail"
  fi

  git -C "$d" commit -qm "bypass" --no-verify >/dev/null 2>&1
  rc=$?
  expect_exit "the hook remains bypassable on purpose" 0 "$rc"
else
  skipped "pre-commit hook and check selection (npm or node not installed)"
fi

# Documentation invariants --------------------------------------------------
if [ -f "$root/scripts/check-docs.sh" ]; then
  out="$(PROJECT_ROOT="$root" bash "$root/scripts/check-docs.sh" 2>&1)"
  rc=$?
  expect_exit "documentation invariants hold" 0 "$rc" "$out"
else
  skipped "documentation invariants (scripts/check-docs.sh absent)"
fi

# Host mode: a host checks its own docs, never the crew folder's -------------
if [ -f "$root/scripts/check-docs.sh" ] && [ -f "$root/agents/templates/AGENTS.host.md" ]; then
  d="$work/hostmode"
  crew="$d/agents-on-deck"
  mkdir -p "$crew/scripts" "$crew/docs" "$d/scripts" "$d/crew-local"
  cp "$root/scripts/verify.sh" "$root/scripts/check-licenses.sh" \
    "$root/scripts/check-scope.sh" "$root/scripts/check-docs.sh" "$crew/scripts/"
  printf 'printf "SELFTEST RAN\\n"\n' >"$crew/scripts/selftest.sh"
  printf '# Crew docs\n\n[broken](./missing.md)\n' >"$crew/docs/index.md"
  cp "$root/agents/templates/AGENTS.host.md" "$d/AGENTS.md"
  : >"$d/agents-on-deck.conf"

  out="$(PROJECT_ROOT="$d" bash "$crew/scripts/check-docs.sh" 2>&1)"
  rc=$?
  expect_exit "docs: host mode passes without scanning the crew folder" 0 "$rc" "$out"
  expect_not_contains "docs: host mode never reports a crew-only link" 'missing\.md' "$out"

  out="$(PROJECT_ROOT="$crew" bash "$crew/scripts/check-docs.sh" 2>&1)"
  rc=$?
  expect_exit "docs: crew mode still fails on that link" 1 "$rc" "$out"
  expect_contains "docs: crew mode names the broken link" 'missing\.md' "$out"

  out="$(PROJECT_ROOT="$d" bash "$crew/scripts/verify.sh" 2>&1)"
  rc=$?
  expect_exit "host verify run passes against the host tree" 0 "$rc" "$out"
  expect_not_contains "host verify run never wires in the crew selftest" 'SELFTEST RAN' "$out"

  out="$(PROJECT_ROOT="$crew" bash "$crew/scripts/verify.sh" --only selftest 2>&1)"
  expect_contains "crew verify run does wire in the crew selftest" 'SELFTEST RAN' "$out"
else
  skipped "host-mode documentation checks (scripts or host template absent)"
fi

printf '\nselftest: %d passed, %d failed, %d skipped.\n' "$pass" "$fail" "$skip"
[ "$fail" -eq 0 ]
