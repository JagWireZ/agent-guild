#!/usr/bin/env bash
# Documentation invariants for a repository that claims "every path is
# documented". Checks relative links, the ADR index, the skill and role
# catalogs, the AGENTS.md layout, and stale references to a deleted checklist.
set -uo pipefail

cd "$(dirname "$0")/.." || exit 1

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
index="docs/decisions/0001-record-decisions.md"
if [ -f "$index" ]; then
  while IFS= read -r adr; do
    n="$(basename "$adr" | cut -d- -f1)"
    grep -qE "^\| ${n} " "$index" || bad "ADR $adr is missing from the index"
  done < <(find docs/decisions -maxdepth 1 -name '[0-9][0-9][0-9][0-9]-*.md' | sort)

  while IFS= read -r n; do
    ls docs/decisions/"${n}"-*.md >/dev/null 2>&1 || bad "index row $n has no file"
  done < <(grep -oE '^\| [0-9]{4} ' "$index" | grep -oE '[0-9]{4}')
else
  bad "missing ADR index: $index"
fi

# Skills catalog ------------------------------------------------------------
section "skills"
skills_index="agents/skills/README.md"
if [ -f "$skills_index" ]; then
  for f in agents/skills/*.md; do
    [ -e "$f" ] || continue
    [ "$(basename "$f")" = "README.md" ] && continue
    name="$(basename "$f" .md)"
    grep -qE "^\| \`${name}\` " "$skills_index" || bad "skill $name is not in the catalog"
  done
  while IFS= read -r name; do
    [ -f "agents/skills/$name.md" ] || bad "catalog lists missing skill $name"
  done < <(grep -oE '^\| `[a-z0-9-]+`' "$skills_index" | sed 's/^| `//; s/`$//')
else
  bad "missing skills catalog: $skills_index"
fi

# Role catalog --------------------------------------------------------------
section "roles"
roles_index="agents/roles/README.md"
if [ -f "$roles_index" ]; then
  for f in agents/roles/*.md; do
    [ -e "$f" ] || continue
    name="$(basename "$f")"
    [ "$name" = "README.md" ] && continue
    grep -qF "(./$name)" "$roles_index" || bad "role $name is not linked from the catalog"
  done
  while IFS= read -r target; do
    [ -f "agents/roles/$target" ] || bad "role catalog links missing $target"
  done < <(grep -oE '\(\./[a-z-]+\.md\)' "$roles_index" | tr -d '()' | sed 's|^\./||')
else
  bad "missing role catalog: $roles_index"
fi

# AGENTS.md layout ----------------------------------------------------------
section "layout"
while IFS= read -r entry; do
  [ -e "$entry" ] || bad "AGENTS.md layout lists missing path $entry"
done < <(sed -nE 's/^[^[:space:]]*── ([^[:space:]]+).*/\1/p' AGENTS.md)

for entry in */; do
  entry="${entry%/}"
  case "$entry" in .git | node_modules | .freebuff | tmp) continue ;; esac
  grep -qE "^[^[:space:]]*── ${entry}/" AGENTS.md ||
    bad "top-level path $entry/ is missing from the AGENTS.md layout"
done

# Stale references ----------------------------------------------------------
section "references"
while IFS= read -r hit; do
  bad "stale checklist reference: $hit"
done < <(
  grep -rnoE '\bH[0-9]{1,2}\b' --include='*.md' . 2>/dev/null |
    grep -vE '^\./(TEMP-CHECKLIST\.md|TEMP-REVIEW-ACTIONS\.md|docs/template-history/)' ||
    true
)

if [ "$fail" -ne 0 ]; then
  printf 'docs: %d problem(s).\n' "$fail"
  exit 1
fi

printf 'docs: links, decisions, catalogs, layout and references are consistent.\n'
