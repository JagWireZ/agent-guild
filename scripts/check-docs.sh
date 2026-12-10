#!/usr/bin/env bash
# Documentation invariants for a repository that claims "every path is
# documented". Checks relative links, the ADR index, the skill and role
# catalogs, the contract layout, and stale references to a deleted checklist.
#
# Roots: PROJECT_ROOT (the environment variable wins, otherwise the parent of
# this script's folder) is the tree whose Markdown is scanned. CREW_ROOT — the
# folder that ships this script — holds the crew's own contract, docs/ and
# agents/, so the same script works when the crew sits in a host subfolder.
set -uo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd -P)" || exit 1
CREW_ROOT="$(cd -- "$SCRIPT_DIR/.." >/dev/null 2>&1 && pwd -P)" || exit 1
requested_root="${PROJECT_ROOT:-$CREW_ROOT}"
PROJECT_ROOT="$(cd -- "$requested_root" >/dev/null 2>&1 && pwd -P)" || {
  printf 'error: PROJECT_ROOT is not a directory: %s\n' "$requested_root" >&2
  exit 1
}
cd "$PROJECT_ROOT" || exit 1

fail=0
bad() { fail=$((fail + 1)); printf '  FAIL: %s\n' "$*"; }
section() { printf '%s:\n' "$1"; }

md_files() {
  find . -name '*.md' \
    -not -path './.git/*' \
    -not -path './node_modules/*' \
    -not -path './.freebuff/*' | sort
}

# Relative links ------------------------------------------------------------
section "links"
while IFS= read -r md; do
  dir="$(dirname "$md")"
  while IFS= read -r raw; do
    link="${raw#](}"
    link="${link%)}"
    case "$link" in
      '' | '#'* | http://* | https://* | mailto:* | *'<'* | *'>'*) continue ;;
    esac
    target="${link%%#*}"
    [ -n "$target" ] || continue
    [ -e "$dir/$target" ] || bad "$md: broken relative link $link"
  done < <(grep -oE '\]\([^)]*\)' "$md" 2>/dev/null || true)
done < <(md_files)

# Decision records ----------------------------------------------------------
section "decisions"
index="$CREW_ROOT/docs/decisions/0001-record-decisions.md"
if [ -f "$index" ]; then
  while IFS= read -r adr; do
    n="$(basename "$adr" | cut -d- -f1)"
    grep -qE "^\| ${n} " "$index" || bad "ADR $adr is missing from the index"
  done < <(find "$CREW_ROOT/docs/decisions" -maxdepth 1 -name '[0-9][0-9][0-9][0-9]-*.md' | sort)

  while IFS= read -r n; do
    ls "$CREW_ROOT/docs/decisions/${n}"-*.md >/dev/null 2>&1 || bad "index row $n has no file"
  done < <(grep -oE '^\| [0-9]{4} ' "$index" | grep -oE '[0-9]{4}')
else
  bad "missing ADR index: $index"
fi

# Skills catalog ------------------------------------------------------------
section "skills"
skills_index="$CREW_ROOT/agents/skills/README.md"
if [ -f "$skills_index" ]; then
  for f in "$CREW_ROOT"/agents/skills/*.md; do
    [ -e "$f" ] || continue
    [ "$(basename "$f")" = "README.md" ] && continue
    name="$(basename "$f" .md)"
    grep -qE "^\| \`${name}\` " "$skills_index" || bad "skill $name is not in the catalog"
  done
  while IFS= read -r name; do
    [ -f "$CREW_ROOT/agents/skills/$name.md" ] || bad "catalog lists missing skill $name"
  done < <(grep -oE '^\| `[a-z0-9-]+`' "$skills_index" | sed 's/^| `//; s/`$//')
else
  bad "missing skills catalog: $skills_index"
fi

# Role catalog --------------------------------------------------------------
section "roles"
roles_index="$CREW_ROOT/agents/roles/README.md"
if [ -f "$roles_index" ]; then
  for f in "$CREW_ROOT"/agents/roles/*.md; do
    [ -e "$f" ] || continue
    name="$(basename "$f")"
    [ "$name" = "README.md" ] && continue
    grep -qF "(./$name)" "$roles_index" || bad "role $name is not linked from the catalog"
  done
  while IFS= read -r target; do
    [ -f "$CREW_ROOT/agents/roles/$target" ] || bad "role catalog links missing $target"
  done < <(grep -oE '\(\./[a-z-]+\.md\)' "$roles_index" | tr -d '()' | sed 's|^\./||')
else
  bad "missing role catalog: $roles_index"
fi

# Contract layout -----------------------------------------------------------
section "layout"
contract="$CREW_ROOT/AGENTS.md"
if [ -f "$contract" ]; then
  while IFS= read -r entry; do
    [ -e "$CREW_ROOT/$entry" ] || bad "contract layout lists missing path $entry"
  done < <(sed -nE 's/^[^[:space:]]*── ([^[:space:]]+).*/\1/p' "$contract")

  for path in "$CREW_ROOT"/*/; do
    entry="$(basename "$path")"
    case "$entry" in .git | node_modules | .freebuff | tmp) continue ;; esac
    grep -qE "^[^[:space:]]*── ${entry}/" "$contract" ||
      bad "top-level path $entry/ is missing from the contract layout"
  done
else
  bad "missing contract: $contract"
fi

# Stale references ----------------------------------------------------------
section "references"
while IFS= read -r hit; do
  bad "stale checklist reference: $hit"
done < <(
  cd "$CREW_ROOT" &&
    grep -rnoE '\bH[0-9]{1,2}\b' --include='*.md' . 2>/dev/null |
    grep -vE '^\./(TEMP-CHECKLIST\.md|TEMP-REVIEW-ACTIONS\.md|docs/template-history/)' || true
)

if [ "$fail" -ne 0 ]; then
  printf 'docs: %d problem(s).\n' "$fail"
  exit 1
fi

printf 'docs: links, decisions, catalogs, layout and references are consistent.\n'
