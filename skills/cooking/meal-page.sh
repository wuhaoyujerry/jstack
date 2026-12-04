#!/usr/bin/env bash
# Builds the gate page of a meal (meal.md, step 4): gate-page.html in the meal folder. The page holds the goal as its subtitle, a
# picture of the dishes in the order of their dependencies, each dish with its ask and the shared decisions, each copied unchanged.
# answer-me-with-html renders it; the script opens no window.
# Usage: meal-page.sh <meal.md>
# Env: IDEA_PAGE_TOOL, the path of am.mjs, as for ../idea/gate-page.sh. When it is set, the script looks nowhere else.
# Output: "goal: <goal line>" and "page: file://<path>" (exit 0); "no page: <reason>" (exit 3).
# Exit: 0 the page is written; 2 a wrong call; 3 the page cannot be built.
set -euo pipefail

# The tool: the override alone when it is set, else the two folders that the tool's own SKILL.md names.
find_tool() {
  local t
  if [ -n "${IDEA_PAGE_TOOL+set}" ]; then
    if [ -r "$IDEA_PAGE_TOOL" ]; then printf '%s\n' "$IDEA_PAGE_TOOL"; return 0; fi
    return 1
  fi
  for t in "$HOME/.agents/skills/answer-me-with-html/scripts/am.mjs" "$HOME/.claude/skills/answer-me-with-html/scripts/am.mjs"; do
    if [ -r "$t" ]; then printf '%s\n' "$t"; return 0; fi
  done
  return 1
}

if [ "$#" -ne 1 ] || [ "$1" = "--help" ] || [ "$1" = "-h" ]; then echo "Usage: meal-page.sh <meal.md>" >&2; exit 2; fi
meal="$1"
[ -f "$meal" ] || { echo "meal-page.sh: no meal file at '$meal'" >&2; exit 2; }
goal="$(sed -n 's/^goal:[[:space:]]*//p' "$meal" | head -n 1 | sed 's/[[:space:]]*$//')"
[ -n "$goal" ] || { echo "meal-page.sh: the meal file at '$meal' has no goal line" >&2; exit 2; }
dir="$(cd "$(dirname "$meal")" && pwd -P)"
name="$(sed -n 's/^# Meal:[[:space:]]*//p' "$meal" | head -n 1 | sed 's/[[:space:]]*$//')"
[ -n "$name" ] || name="$(basename "$dir")"
page="$dir/gate-page.html"

# A page of an earlier gate must not outlive a failure of this one.
rm -f -- "$page"

no_page() { echo "no page: $1"; exit 3; }
# dishes: "<dish>|<depends on>" for each row of the table under "## Dishes", with "none" as an empty list.
dishes="$(awk '
  /^## / { on = ($0 ~ /^## Dishes[ \t]*$/); next }
  on && /^[ \t]*\|/ {
    row = $0; sub(/^[ \t]*\|/, "", row); sub(/\|[ \t]*$/, "", row)
    split(row, c, "|"); d = c[1]; p = c[2]
    gsub(/^[ \t`]+|[ \t`]+$/, "", d); gsub(/^[ \t]+|[ \t]+$/, "", p); gsub(/`/, "", p)
    if (d == "" || d == "dish" || d ~ /^:?-+:?$/) next
    if (p == "" || p == "-" || tolower(p) == "none") p = ""
    print d "|" p
  }
' "$meal")"
[ -n "$dishes" ] || no_page "the meal file lists no dish"
node_major="$(node -p 'process.versions.node.split(".")[0]' 2>/dev/null || true)"
case "$node_major" in ''|*[!0-9]*) node_major=0 ;; esac
[ "$node_major" -ge 20 ] || no_page "Node.js 20 or later is not on PATH"
tool="$(find_tool)" || no_page "answer-me-with-html is not installed"

draft="$(mktemp "${TMPDIR:-/tmp}/meal-page.XXXXXX")"
trap 'rm -f -- "$draft"' EXIT
{
  printf -- '---\ntitle: "Meal: %s"\nsubtitle: %s\nfile: meal-%s\ncols: 2\nstyle: off\n---\n' "$name" "$goal" "$name"
  printf '\n## The dishes {span=2}\n```flow LR\n'
  # A dish starts after each dish it depends on; a dish with none stands alone. A slug is a node as it is; other text goes in
  # brackets, which make any text a node.
  node_of() { case "$1" in *[!A-Za-z0-9_.-]*) printf '[%s]' "$1" ;; *) printf '%s' "$1" ;; esac; }
  printf '%s\n' "$dishes" | while IFS='|' read -r d p; do
    if [ -z "$p" ]; then printf '[%s]\n' "$d"; continue; fi
    printf '%s\n' "$p" | tr ',' '\n' | sed 's/^[[:space:]]*//; s/[[:space:]]*$//' | grep . | while IFS= read -r q; do
      printf '%s -> %s\n' "$(node_of "$q")" "$(node_of "$d")"
    done
  done
  printf '```\n\n## What each dish does {span=2}\n'
  printf '%s\n' "$dishes" | while IFS='|' read -r d p; do
    ask="$(sed -n 's/^ask:[[:space:]]*//p' "$dir/$d/ledger.md" 2>/dev/null | head -n 1 || true)"
    printf -- '- **%s**: %s' "$d" "${ask:-no ledger yet}"
    if [ -n "$p" ]; then printf ' (after %s)' "$p"; fi
    printf '\n'
  done
  shared="$(awk '/^## /{ on = ($0 ~ /^## Shared decisions[ \t]*$/); next } on && /[^ \t]/' "$meal")"
  printf '\n## Shared decisions {span=2}\n%s\n' "${shared:-- none}"
} > "$draft"

code=0
out="$(node "$tool" render "$draft" -o "$page" --no-open 2>&1)" || code=$?
if [ "$code" -eq 0 ] && [ -s "$page" ] && printf '%s\n' "$out" | grep -q '^✓'; then
  echo "goal: $goal"
  echo "page: file://$page"
  exit 0
fi
rm -f -- "$page"
no_page "answer-me-with-html failed: $(printf '%s\n' "$out" | grep -m1 '^✗' || printf '%s\n' "$out" | head -n 1)"
