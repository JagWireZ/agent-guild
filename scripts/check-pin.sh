#!/usr/bin/env bash
# Report whether the pinned crew folder is the clean, tagged copy the pin
# claims. The pin is the version (docs/hiring.md), so a local edit or a HEAD that
# is not a tag is the one case where `crew_version` and the content can disagree.
#
# Verdicts:
#   clean repo, HEAD is an exact tag     exit 0, prints the tag
#   clean repo, HEAD is not a tag        exit 0, prints `not a tag` as a warning
#   dirty repo                          exit 0, prints the count and up to ten
#                                       changed paths; exit 1 when CREW_CLEAN=1
#   no crew folder, or a copied crew    exit 3 (skipped): there is no pin to read
#
# A warning is still exit 0: the check reports the situation, it does not fail
# the gate. `CREW_CLEAN=1` is the switch that makes a dirty pin a failure, so the
# rule is Enforced over local edits only when the host asks for it.
#
# The crew folder is read from `crew_dir` in guild.conf through
# scripts/check-crew.sh --print, never hardcoded; the documented default is the
# fallback. Ignored files (`.crew/` task scratch) never appear in
# `git status --porcelain`, so scratch does not mark the pin dirty.
#
# usage: scripts/check-pin.sh
#
# Roots: PROJECT_ROOT (the environment variable wins, otherwise the parent of
# this script's folder) is the host whose pin is reported.
set -uo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd -P)" || exit 1
requested_root="${PROJECT_ROOT:-$SCRIPT_DIR/..}"
PROJECT_ROOT="$(cd -- "$requested_root" >/dev/null 2>&1 && pwd -P)" || {
  printf 'error: PROJECT_ROOT is not a directory: %s\n' "$requested_root" >&2
  exit 2
}
cd "$PROJECT_ROOT" || exit 2

crew_dir="agent-guild"
if [ -f "$SCRIPT_DIR/check-crew.sh" ]; then
  printed="$(PROJECT_ROOT="$PROJECT_ROOT" bash "$SCRIPT_DIR/check-crew.sh" --print crew_dir 2>/dev/null)"
  rc=$?
  if [ "$rc" -eq 0 ] && [ -n "$printed" ]; then crew_dir="$printed"; fi
fi

crew_root="$PROJECT_ROOT/$crew_dir"
if [ ! -d "$crew_root" ]; then
  printf 'no crew folder at %s; nothing to pin (skipped).\n' "$crew_dir"
  exit 3
fi

# A plain copy inside a host is part of the host's worktree, so `git -C` would
# answer with the host's repository. The crew folder must be its own top level.
top="$(git -C "$crew_root" rev-parse --show-toplevel 2>/dev/null || true)"
if [ "$top" != "$crew_root" ]; then
  printf 'copied crew at %s/: no pin to check (skipped).\n' "$crew_dir"
  exit 3
fi

tag="$(git -C "$crew_root" tag --points-at HEAD 2>/dev/null | LC_ALL=C sort | sed -n '1p')"
dirty="$(git -C "$crew_root" status --porcelain 2>/dev/null)"
dirty_count=0
if [ -n "$dirty" ]; then
  dirty_count="$(printf '%s\n' "$dirty" | wc -l | tr -d '[:space:]')"
fi

if [ "$dirty_count" -eq 0 ]; then
  if [ -n "$tag" ]; then
    printf 'pin: crew folder %s is at tag %s, clean.\n' "$crew_dir" "$tag"
    exit 0
  fi
  printf 'pin: crew folder %s is clean, but HEAD is not a tag (the pin should be a tag).\n' "$crew_dir"
  exit 0
fi

printf 'pin: crew folder %s has %s uncommitted change(s); a local edit is a fork, not an upgrade.\n' \
  "$crew_dir" "$dirty_count"
printf '%s\n' "$dirty" | sed -n '1,10p' | sed 's/^/  /'
if [ "$dirty_count" -gt 10 ]; then
  printf '  ... and %s more\n' "$((dirty_count - 10))"
fi
if [ -n "$tag" ]; then
  printf 'pin: HEAD still carries tag %s; the changed files above are not in it.\n' "$tag"
fi
if [ "${CREW_CLEAN:-0}" = "1" ]; then
  printf 'pin: CREW_CLEAN=1, so a dirty pin fails the gate.\n'
  exit 1
fi
exit 0
