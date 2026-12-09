#!/usr/bin/env bash
# Diff-scope check: fail when a changed file is outside the allowed paths.
#
# usage: scripts/check-scope.sh [--base REF] PATH...
#
# PATH may be a file, a directory (allow everything below it), or a shell glob.
# The base ref defaults to $SCOPE_BASE, then to master (docs/decisions/0004).
# Changed means: anything that differs from the base, plus staged, unstaged,
# and untracked files, so the check holds before a commit exists.
set -uo pipefail

cd "$(dirname "$0")/.." || exit 1

usage() {
  printf 'usage: %s [--base REF] PATH...\n\n' "$0"
  printf 'Fails when a changed file is outside PATH (file, directory, or glob).\n'
  printf 'Base ref: --base, else $SCOPE_BASE, else master.\n'
}

base="${SCOPE_BASE:-master}"
allowed=()

while [ "$#" -gt 0 ]; do
  case "$1" in
    --base)
      [ "$#" -ge 2 ] || { printf 'error: --base needs a ref\n' >&2; exit 2; }
      base="$2"
      shift 2
      ;;
    --base=*)
      base="${1#--base=}"
      shift
      ;;
    -h | --help)
      usage
      exit 0
      ;;
    -*)
      printf 'error: unknown option: %s\n' "$1" >&2
      usage >&2
      exit 2
      ;;
    *)
      allowed+=("$1")
      shift
      ;;
  esac
done

if [ "${#allowed[@]}" -eq 0 ]; then
  printf 'error: at least one allowed path is required\n' >&2
  usage >&2
  exit 2
fi

if ! git rev-parse --git-dir >/dev/null 2>&1; then
  printf 'error: not a git repository\n' >&2
  exit 1
fi

if ! git rev-parse --verify --quiet "$base^{commit}" >/dev/null; then
  printf 'error: base ref "%s" does not exist; pass --base REF\n' "$base" >&2
  exit 1
fi

is_allowed() {
  local file="$1" pattern
  shift
  for pattern in "$@"; do
    # The right side stays unquoted inside [[ ]] so wildcards in the pattern
    # keep their meaning; quoting it would make every glob a literal string.
    # A directory pattern also allows everything below it.
    # shellcheck disable=SC2053 # unquoted on purpose: these are globs
    if [[ "$file" == $pattern || "$file" == "${pattern%/}"/* ]]; then
      return 0
    fi
  done
  return 1
}

changed=$(
  {
    git diff --name-only "$base" --
    git ls-files --others --exclude-standard
  } | sort -u
)

if [ -z "$changed" ]; then
  printf 'scope: no changed files against %s\n' "$base"
  exit 0
fi

total=0
outside=()
while IFS= read -r file; do
  [ -n "$file" ] || continue
  total=$((total + 1))
  if ! is_allowed "$file" "${allowed[@]}"; then
    outside+=("$file")
  fi
done <<<"$changed"

if [ "${#outside[@]}" -ne 0 ]; then
  printf 'scope: %d of %d changed file(s) outside the allowed paths:\n' \
    "${#outside[@]}" "$total"
  printf '  %s\n' "${outside[@]}"
  printf 'allowed:\n'
  printf '  %s\n' "${allowed[@]}"
  printf 'If the change is legitimate, widen the path set with the human owner.\n'
  exit 1
fi

printf 'scope: %d changed file(s), all inside the allowed paths\n' "$total"
