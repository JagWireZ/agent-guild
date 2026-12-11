#!/usr/bin/env bash
# Thin host wrapper: a host keeps this file as scripts/verify.sh.
#
# It resolves the host root, points PROJECT_ROOT at it, and runs the crew's own
# verify.sh. Every argument and environment variable is forwarded untouched, so
# --only, --list, REQUIRE_TOOLING, SCOPE_PATHS and SCOPE_BASE behave exactly as
# they do in the crew repository.
#
# Install: run the crew's scripts/hire.sh, which copies this file to
# <host>/scripts/verify.sh and makes it executable. In the crew repository this
# file is installer input only; it is never the crew's own verify script.
#
# The crew folder is named in one place, crew_dir in guild.conf. The
# literal default below is the fallback for a host whose config is absent or
# does not set crew_dir, and it must stay equal to the config's documented
# default.
set -uo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd -P)" || exit 1
HOST_ROOT="$(cd -- "$SCRIPT_DIR/.." >/dev/null 2>&1 && pwd -P)" || exit 1

crew_dir="agent-guild"
config="$HOST_ROOT/guild.conf"
if [ -f "$config" ]; then
  configured="$(sed -n 's/^[[:space:]]*crew_dir[[:space:]]*=[[:space:]]*//p' "$config" |
    sed -e 's/[[:space:]]*$//' | sed -n '1p')"
  if [ -n "$configured" ]; then crew_dir="$configured"; fi
fi

crew="$HOST_ROOT/$crew_dir"
if [ ! -f "$crew/scripts/verify.sh" ]; then
  printf 'error: crew verify script not found: %s\n' "$crew/scripts/verify.sh" >&2
  printf 'Install the crew at %s/, or set crew_dir in guild.conf.\n' "$crew_dir" >&2
  exit 1
fi

PROJECT_ROOT="$HOST_ROOT"
export PROJECT_ROOT
# The crew's verify.sh checks the host's docs in host mode: the crew folder's own
# links and catalogs are checked in the crew repository, not from here.
CREW_MODE=host
export CREW_MODE
exec bash "$crew/scripts/verify.sh" "$@"
