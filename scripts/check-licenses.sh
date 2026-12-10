#!/usr/bin/env bash
# Dependency license check: every installed dependency must be inside the
# allow-list approved in docs/decisions/0003.
#
# Exit codes: 0 = all inspected dependencies allowed; 1 = at least one is not
# allowed or has an unknown license; 3 = skipped, nothing could be inspected.
# A skip is not a pass, and verify.sh reports it as "skipped".
#
# Coverage: Node is scanned natively (no tool to install, transitive resolves
# included). Go, Python and Rust are delegated to the checker named in 0003 and
# skipped when that checker is absent.
#
# License expressions are read as SPDX, not as a flat string:
#   OR    a choice; allowed when either side is allowed.
#   AND   a conjunction; allowed only when every side is allowed.
#   WITH  an exception; allowed only when the base license is allowed and the
#         exception is on the list below.
# Parentheses are honoured, so "(MIT OR Apache-2.0) AND GPL-3.0" is denied.
# An expression this parser cannot read completely fails closed.
#
# Roots: PROJECT_ROOT (the environment variable wins, otherwise the parent of
# this script's folder) is the project whose dependencies are inspected. The
# allow-list below ships inside this script, so nothing is read relative to the
# project root.
set -uo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd -P)" || exit 1
requested_root="${PROJECT_ROOT:-$SCRIPT_DIR/..}"
PROJECT_ROOT="$(cd -- "$requested_root" >/dev/null 2>&1 && pwd -P)" || {
  printf 'error: PROJECT_ROOT is not a directory: %s\n' "$requested_root" >&2
  exit 1
}
cd "$PROJECT_ROOT" || exit 1

# Permissive allow-list, docs/decisions/0003. Copyleft or unlisted licenses
# need the owner's recorded exception. blueoak-1.0.0, cc0-1.0 and cc-by-3.0 are
# here because license-checker's own tree carries them, not because a project
# chose them; all three are permissive or public-domain data licenses.
allow_list="mit apache-2.0 bsd-2-clause bsd-3-clause isc 0bsd mpl-2.0 blueoak-1.0.0 cc0-1.0 cc-by-3.0"

# Attached exceptions that are permissive and do not change the base grant.
# Anything else with WITH goes to the owner (docs/decisions/0003).
exception_list="llvm-exception"

normalize() {
  printf '%s\n' "$1" |
    tr '[:upper:]' '[:lower:]' |
    sed -e 's/[*]//g' \
      -e 's/[[:space:]][[:space:]]*/ /g' \
      -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//'
}

# pip-licenses and npm's legacy fields report human names rather than SPDX
# identifiers. Only whole strings are canonicalized; operators are not.
canonical_name() {
  case "$(normalize "$1")" in
    "mit license" | "the mit license" | "mit/x11") printf 'mit' ;;
    "apache software license" | "apache license 2.0") printf 'apache-2.0' ;;
    "isc license" | "isc license (iscl)") printf 'isc' ;;
    "mozilla public license 2.0" | "mozilla public license 2.0 (mpl 2.0)") printf 'mpl-2.0' ;;
    *) normalize "$1" ;;
  esac
}

is_license() {
  local id item
  id="$(canonical_name "$1")"
  for item in $allow_list; do
    if [ "$id" = "$item" ]; then return 0; fi
  done
  return 1
}

is_exception() {
  local id item
  id="$(normalize "$1")"
  for item in $exception_list; do
    if [ "$id" = "$item" ]; then return 0; fi
  done
  return 1
}

# Recursive-descent parser over a global token array. Every function consumes
# what it reads even when the branch is disallowed, so the index stays aligned
# and a malformed expression is detected as a leftover token.
tokens=()
pos=0

tokenize() {
  local expr
  expr="$(normalize "$1" |
    sed -e 's/(/ ( /g' -e 's/)/ ) /g' \
      -e 's/[[:space:]][[:space:]]*/ /g' \
      -e 's/^ //' -e 's/ $//')"
  tokens=()
  if [ -n "$expr" ]; then
    # A herestring is newline-terminated, so `read -a` sees the last token.
    read -r -a tokens <<<"$expr"
  fi
  pos=0
}

peek() { printf '%s' "${tokens[pos]:-}"; }

parse_expr() { parse_or; }

parse_or() {
  local ok=0
  parse_and && ok=1
  while [ "$(peek)" = "or" ]; do
    pos=$((pos + 1))
    parse_and && ok=1
  done
  [ "$ok" -eq 1 ]
}

parse_and() {
  local ok=1
  parse_with || ok=0
  while [ "$(peek)" = "and" ]; do
    pos=$((pos + 1))
    parse_with || ok=0
  done
  [ "$ok" -eq 1 ]
}

parse_with() {
  local base_ok=0 exc
  parse_atom && base_ok=1
  if [ "$(peek)" = "with" ]; then
    pos=$((pos + 1))
    exc="$(peek)"
    pos=$((pos + 1))
    [ "$base_ok" -eq 1 ] && is_exception "$exc" && return 0
    return 1
  fi
  [ "$base_ok" -eq 1 ]
}

parse_atom() {
  local tok ok=0
  tok="$(peek)"
  if [ "$tok" = "(" ]; then
    pos=$((pos + 1))
    parse_expr && ok=1
    if [ "$(peek)" = ")" ]; then
      pos=$((pos + 1))
    else
      return 1
    fi
    [ "$ok" -eq 1 ]
    return
  fi
  if [ -z "$tok" ] || [ "$tok" = ")" ] || [ "$tok" = "and" ] || [ "$tok" = "or" ] || [ "$tok" = "with" ]; then
    return 1
  fi
  pos=$((pos + 1))
  is_license "$tok"
}

allowed() {
  local expr
  expr="$(normalize "$1")"
  [ -n "$expr" ] || return 1

  # A human-readable single name, e.g. "MIT License" or "ISC License (ISCL)".
  # Canonicalized before tokenizing, so its parentheses are not operators.
  if is_license "$expr"; then return 0; fi

  # No operators and no recognizable single name: fail closed.
  if ! printf '%s' "$expr" | grep -qiE '(^| )(and|or|with)( |$)|[()]'; then
    return 1
  fi

  tokenize "$expr"
  [ "${#tokens[@]}" -gt 0 ] || return 1
  parse_expr || return 1
  # Leftover tokens mean the expression did not parse; fail closed.
  [ "$pos" -eq "${#tokens[@]}" ]
}

sources=0
checked=0
violations=0

report() {
  checked=$((checked + 1))
  if ! allowed "$2"; then
    violations=$((violations + 1))
    printf '  not allowed: %s (%s)\n' "$1" "${2:-UNKNOWN}"
  fi
}

# Node: read every installed package manifest, including nested node_modules so
# transitive dependencies are covered without anyone remembering them.
if [ -d node_modules ] && command -v node >/dev/null 2>&1; then
  sources=$((sources + 1))
  printf 'node:\n'
  while IFS=$'\t' read -r dep license; do
    [ -n "$dep" ] || continue
    report "$dep" "$license"
  done < <(node <<'NODE'
const fs = require('fs');
const path = require('path');

function packageDirs(dir) {
  let entries;
  try { entries = fs.readdirSync(dir, { withFileTypes: true }); } catch { return []; }
  const out = [];
  for (const entry of entries) {
    if (!entry.isDirectory() || entry.name.startsWith('.')) continue;
    if (entry.name.startsWith('@')) {
      const scope = path.join(dir, entry.name);
      let scoped = [];
      try { scoped = fs.readdirSync(scope, { withFileTypes: true }); } catch { continue; }
      for (const s of scoped) {
        if (s.isDirectory() && !s.name.startsWith('.')) out.push(path.join(scope, s.name));
      }
    } else {
      out.push(path.join(dir, entry.name));
    }
  }
  return out;
}

function licenseOf(manifest) {
  if (typeof manifest.license === 'string') return manifest.license;
  if (Array.isArray(manifest.licenses)) {
    const list = manifest.licenses
      .map((l) => (typeof l === 'string' ? l : l && l.type))
      .filter(Boolean);
    if (list.length) return list.join(' OR ');
  }
  if (manifest.license && typeof manifest.license.type === 'string') return manifest.license.type;
  return 'UNKNOWN';
}

const seen = new Set();
function visit(pkgDir) {
  const nested = path.join(pkgDir, 'node_modules');
  let manifest = null;
  try { manifest = JSON.parse(fs.readFileSync(path.join(pkgDir, 'package.json'), 'utf8')); }
  catch { manifest = null; }
  if (manifest) {
    const key = `${manifest.name || pkgDir}@${manifest.version || '?'}`;
    if (!seen.has(key)) {
      seen.add(key);
      process.stdout.write(`${key}\t${licenseOf(manifest)}\n`);
    }
  }
  // Recurse even without a manifest: a wrapper directory can still contain
  // installed dependencies, and skipping them would be a silent gap.
  if (fs.existsSync(nested)) for (const d of packageDirs(nested)) visit(d);
}

for (const d of packageDirs('node_modules')) visit(d);
NODE
  )
elif [ -d node_modules ]; then
  printf 'node: skipped (node_modules present but node is not installed)\n'
fi

# Go
if [ -f go.mod ]; then
  if command -v go-licenses >/dev/null 2>&1; then
    sources=$((sources + 1))
    printf 'go:\n'
    while IFS=, read -r dep _ license; do
      [ -n "$dep" ] || continue
      report "$dep" "$license"
    done < <(go-licenses csv ./... 2>/dev/null)
  else
    printf 'go: skipped (go-licenses not installed)\n'
  fi
fi

# Python
if [ -f pyproject.toml ] || [ -f setup.cfg ]; then
  if command -v pip-licenses >/dev/null 2>&1 && command -v python3 >/dev/null 2>&1; then
    sources=$((sources + 1))
    printf 'python:\n'
    while IFS=$'\t' read -r dep license; do
      [ -n "$dep" ] || continue
      report "$dep" "$license"
    done < <(pip-licenses --format=json 2>/dev/null | python3 -c '
import json, sys
try:
    rows = json.load(sys.stdin)
except ValueError:
    rows = []
for row in rows:
    print("{}\t{}".format(row.get("Name", "?"), row.get("License") or "UNKNOWN"))
')
  else
    printf 'python: skipped (pip-licenses not installed)\n'
  fi
fi

# Rust: the policy lives in deny.toml, which is a project decision.
if [ -f Cargo.toml ]; then
  if command -v cargo-deny >/dev/null 2>&1 && [ -f deny.toml ]; then
    sources=$((sources + 1))
    printf 'rust:\n'
    if ! cargo deny check licenses; then
      violations=$((violations + 1))
      printf '  cargo-deny reported license problems\n'
    fi
  else
    printf 'rust: skipped (needs cargo-deny and a deny.toml)\n'
  fi
fi

if [ "$sources" -eq 0 ]; then
  printf 'licenses: skipped (no installed dependency tree or checker found)\n'
  exit 3
fi

if [ "$violations" -ne 0 ]; then
  printf 'licenses: %d violation(s) in %d checked dependenc(ies).\n' "$violations" "$checked"
  printf 'Unlisted licenses need the owner'"'"'s recorded approval (docs/decisions/0003).\n'
  printf 'Expressions are read as SPDX: OR is a choice, AND requires every side.\n'
  exit 1
fi

printf 'licenses: %d dependenc(ies) checked, all inside the allow-list.\n' "$checked"
exit 0
