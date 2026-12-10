#!/usr/bin/env bash
# Documentation invariants for a repository that claims "every path is
# documented". Checks relative links, the ADR index, the skill and role
# catalogs, the contract layout, and stale references to a retired checklist.
#
# Modes (CREW_MODE):
#   crew (default)  this crew repository: every section runs against CREW_ROOT,
#                   the folder that ships this script.
#   host            a host project that keeps the crew in a subfolder: the host's
#                   own Markdown, ADR index, catalogs and layout are checked,
#                   crew_dir/ (default agent-guild) and overlay_dir/ (default
#                   crew-local) are excluded from the link, ADR and reference
#                   scans, the crew's own catalogs are not required, and the
#                   host contract is AGENTS.md at the host root.
# With CREW_MODE unset the mode follows PROJECT_ROOT: the crew root means crew
# mode, any other root means host mode.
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

if [ -n "${CREW_MODE:-}" ]; then
  mode="$CREW_MODE"
elif [ "$PROJECT_ROOT" = "$CREW_ROOT" ]; then
  mode=crew
else
  mode=host
fi
case "$mode" in
  crew | host) ;;
  *)
    printf 'error: CREW_MODE must be crew or host, got %s\n' "$mode" >&2
    exit 2
    ;;
esac

# The crew folder and the overlay are the host's content by delivery, not by
# authorship: their links and references belong to a crew-mode run. The two
# names come from guild.conf with the same documented defaults the host
# wrapper uses; the full parser arrives with the config validator.
crew_dir="agent-guild"
overlay_dir="crew-local"
if [ "$mode" = "host" ] && [ -f "$PROJECT_ROOT/guild.conf" ]; then
  configured="$(sed -n 's/^[[:space:]]*crew_dir[[:space:]]*=[[:space:]]*//p' "$PROJECT_ROOT/guild.conf" |
    sed -e 's/[[:space:]]*$//' | sed -n '1p')"
  if [ -n "$configured" ]; then crew_dir="$configured"; fi
  configured="$(sed -n 's/^[[:space:]]*overlay_dir[[:space:]]*=[[:space:]]*//p' "$PROJECT_ROOT/guild.conf" |
    sed -e 's/[[:space:]]*$//' | sed -n '1p')"
  if [ -n "$configured" ]; then overlay_dir="$configured"; fi
fi

fail=0
bad() { fail=$((fail + 1)); printf '  FAIL: %s\n' "$*"; }
section() { printf '%s:\n' "$1"; }

skip_args=(
  -not -path './.git/*'
  -not -path './node_modules/*'
  -not -path './.freebuff/*'
)
if [ "$mode" = "host" ]; then
  skip_args+=(-not -path "./$crew_dir/*" -not -path "./$overlay_dir/*")
fi

md_files() {
  find . -name '*.md' "${skip_args[@]}" | sort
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
if [ "$mode" = "crew" ]; then
  decisions_root="$CREW_ROOT/docs/decisions"
else
  decisions_root="$PROJECT_ROOT/docs/decisions"
fi
index="$decisions_root/0001-record-decisions.md"
if [ -f "$index" ]; then
  while IFS= read -r adr; do
    n="$(basename "$adr" | cut -d- -f1)"
    grep -qE "^\| ${n} " "$index" || bad "ADR $adr is missing from the index"
  done < <(find "$decisions_root" -maxdepth 1 -name '[0-9][0-9][0-9][0-9]-*.md' | sort)

  while IFS= read -r n; do
    ls "$decisions_root/${n}"-*.md >/dev/null 2>&1 || bad "index row $n has no file"
  done < <(grep -oE '^\| [0-9]{4} ' "$index" | grep -oE '[0-9]{4}')
elif [ "$mode" = "crew" ] || [ -d "$decisions_root" ]; then
  bad "missing ADR index: $index"
else
  printf '  no docs/decisions/ in this host; nothing to check\n'
fi

# Skills catalog ------------------------------------------------------------
section "skills"
if [ "$mode" = "crew" ]; then
  skills_root="$CREW_ROOT/agents/skills"
else
  skills_root="$PROJECT_ROOT/agents/skills"
fi
skills_index="$skills_root/README.md"
if [ -f "$skills_index" ]; then
  for f in "$skills_root"/*.md; do
    [ -e "$f" ] || continue
    [ "$(basename "$f")" = "README.md" ] && continue
    name="$(basename "$f" .md)"
    grep -qE "^\| \`${name}\` " "$skills_index" || bad "skill $name is not in the catalog"
  done
  while IFS= read -r name; do
    [ -f "$skills_root/$name.md" ] || bad "catalog lists missing skill $name"
  done < <(grep -oE '^\| `[a-z0-9-]+`' "$skills_index" | sed 's/^| `//; s/`$//')
elif [ "$mode" = "crew" ] || [ -d "$skills_root" ]; then
  bad "missing skills catalog: $skills_index"
else
  printf '  no agents/skills/ in this host; the crew catalog is not required\n'
fi

# Role catalog --------------------------------------------------------------
section "roles"
if [ "$mode" = "crew" ]; then
  roles_root="$CREW_ROOT/agents/roles"
else
  roles_root="$PROJECT_ROOT/agents/roles"
fi
roles_index="$roles_root/README.md"
if [ -f "$roles_index" ]; then
  for f in "$roles_root"/*.md; do
    [ -e "$f" ] || continue
    name="$(basename "$f")"
    [ "$name" = "README.md" ] && continue
    grep -qF "(./$name)" "$roles_index" || bad "role $name is not linked from the catalog"
  done
  while IFS= read -r target; do
    [ -f "$roles_root/$target" ] || bad "role catalog links missing $target"
  done < <(grep -oE '\(\./[a-z-]+\.md\)' "$roles_index" | tr -d '()' | sed 's|^\./||')
elif [ "$mode" = "crew" ] || [ -d "$roles_root" ]; then
  bad "missing role catalog: $roles_index"
else
  printf '  no agents/roles/ in this host; the crew catalog is not required\n'
fi

# Contract layout -----------------------------------------------------------
section "layout"
if [ "$mode" = "crew" ]; then
  contract="$CREW_ROOT/CREW.md"
else
  contract="$PROJECT_ROOT/AGENTS.md"
fi
if [ -f "$contract" ]; then
  while IFS= read -r entry; do
    [ -e "$PROJECT_ROOT/$entry" ] || bad "contract layout lists missing path $entry"
  done < <(sed -nE 's/^[^[:space:]]*── ([^[:space:]]+).*/\1/p' "$contract")

  for path in "$PROJECT_ROOT"/*/; do
    entry="$(basename "$path")"
    # Generated and tool-owned directories are not project layout: every Python
    # host grows __pycache__/ and caches the moment a check runs, and requiring
    # a contract line for each would make the docs check fail for no reason.
    case "$entry" in
      .git | node_modules | .freebuff | tmp) continue ;;
      .venv | venv | __pycache__ | .pytest_cache | .mypy_cache | .ruff_cache | *.egg-info) continue ;;
    esac
    if [ "$mode" = "host" ] &&
      { [ "$entry" = "$crew_dir" ] || [ "$entry" = "$overlay_dir" ]; }; then
      continue
    fi
    grep -qE "^[^[:space:]]*── ${entry}/" "$contract" ||
      bad "top-level path $entry/ is missing from the contract layout"
  done
elif [ "$mode" = "crew" ]; then
  bad "missing contract: $contract"
else
  printf '  no host contract at AGENTS.md; layout not checked\n'
fi

# Stale references ----------------------------------------------------------
section "references"
if [ "$mode" = "crew" ]; then
  scan_root="$CREW_ROOT"
  exclude='^\./docs/template-history/'
else
  scan_root="$PROJECT_ROOT"
  exclude="^\./(docs/template-history/|${crew_dir}/|${overlay_dir}/)"
fi
while IFS= read -r hit; do
  bad "stale checklist reference: $hit"
done < <(
  cd "$scan_root" &&
    grep -rnoE '\bH[0-9]{1,2}\b' --include='*.md' . 2>/dev/null |
    grep -vE "$exclude" || true
)

if [ "$fail" -ne 0 ]; then
  printf 'docs (%s mode): %d problem(s).\n' "$mode" "$fail"
  exit 1
fi

printf 'docs (%s mode): links, decisions, catalogs, layout and references are consistent.\n' "$mode"
