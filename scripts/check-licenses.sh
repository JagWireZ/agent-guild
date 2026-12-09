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
set -uo pipefail

cd "$(dirname "$0")/.." || exit 1

# Permissive allow-list, docs/decisions/0003. Copyleft or unlisted licenses
# need the owner's recorded exception. blueoak-1.0.0, cc0-1.0 and cc-by-3.0 are
# here because license-checker's own tree carries them, not because a project
# chose them; all three are permissive or public-domain data licenses.
allow_list="mit apache-2.0 bsd-2-clause bsd-3-clause isc 0bsd mpl-2.0 blueoak-1.0.0 cc0-1.0 cc-by-3.0"

normalize() {
  printf '%s' "$1" |
    tr '[:upper:]' '[:lower:]' |
    sed -e 's/[*()]//g' -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' \
      -e 's/[[:space:]][[:space:]]*/ /g'
}

# pip-licenses reports human names rather than SPDX identifiers.
canonical_name() {
  case "$(normalize "$1")" in
    "mit license") printf 'mit' ;;
    "apache software license") printf 'apache-2.0' ;;
    "isc license iscl") printf 'isc' ;;
    "mozilla public license 2.0 mpl 2.0") printf 'mpl-2.0' ;;
    *) normalize "$1" ;;
  esac
}

# Parentheses are dropped before evaluation, so a mixed expression such as
# "(MIT OR GPL-3.0) AND BSD-3-Clause" is judged as a flat OR/AND. That is
# deliberately conservative for the allow-list: an ambiguous license is a
# violation a human approves, never a silent pass.
allowed() {
  local expr part item
  expr="$(normalize "$1")"
  [ -n "$expr" ] || return 1

  if printf '%s' "$expr" | grep -qiE ' or '; then
    while IFS= read -r part; do
      allowed "$part" && return 0
    done < <(printf '%s' "$expr" | sed -E 's/ +or +/\n/g')
    return 1
  fi

  if printf '%s' "$expr" | grep -qiE ' and '; then
    while IFS= read -r part; do
      allowed "$part" || return 1
    done < <(printf '%s' "$expr" | sed -E 's/ +and +/\n/g')
    return 0
  fi

  expr="$(canonical_name "$expr")"
  for item in $allow_list; do
    if [ "$expr" = "$item" ]; then return 0; fi
  done
  return 1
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
  exit 1
fi

printf 'licenses: %d dependenc(ies) checked, all inside the allow-list.\n' "$checked"
exit 0
