#!/usr/bin/env bash
# Tests skills/cooking/meal-page.sh in a temporary directory: the draft it builds from a meal file, and each reason for no page.
# A stub of the tool keeps the draft; no case needs the real answer-me-with-html.
# Usage: tests/meal-page.sh
set -u

src="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
T="$(cd "$(mktemp -d)" && pwd -P)"; trap 'rm -rf "$T"' EXIT
script="$src/skills/cooking/meal-page.sh"
export TMPDIR="$T/tmp"; mkdir -p "$TMPDIR"

fails=0
ok() { echo "ok   $1"; }
bad() { echo "FAIL $1"; fails=$((fails + 1)); }
check() { local name="$1"; shift; if "$@" >/dev/null 2>&1; then ok "$name"; else bad "$name"; fi; }
holds() { grep -Fxq -- "$2" "$1"; }   # holds <file> <whole line>

# The stub writes a page that holds the draft; STUB_MODE=fail answers as the tool does to a bad draft.
stub="$T/am.mjs"
cat > "$stub" <<'S'
import { readFileSync, writeFileSync } from "node:fs";
const a = process.argv.slice(2);
if (process.env.STUB_MODE === "fail") { console.log("✗ L3 bad"); process.exit(1); }
const out = a[a.indexOf("-o") + 1];
writeFileSync(out, readFileSync(a[1], "utf8"));
console.log(`✓ ${out}`);
S

m="$T/meals/checkout"; mkdir -p "$m/cart-export"
cat > "$m/meal.md" <<'M'
# Meal: checkout
goal: an operator can total a cart and export it
gate: open

## Shared decisions
- Standard library only.

## Dishes
| dish | depends on |
|---|---|
| cart-totals | none |
| cart-export | cart-totals |
| cart-email | cart-totals, cart-export |
M
printf '# cart-export\nask: export a cart as CSV\n' > "$m/cart-export/ledger.md"

out="$(IDEA_PAGE_TOOL="$stub" "$script" "$m/meal.md")"; code=$?
p="$m/gate-page.html"
check "page: exit 0" test "$code" -eq 0
check "page: goal line" holds <(printf '%s\n' "$out") "goal: an operator can total a cart and export it"
check "page: page line" holds <(printf '%s\n' "$out") "page: file://$p"
check "page: goal as subtitle" holds "$p" "subtitle: an operator can total a cart and export it"
check "page: a dish of no dependency stands alone" holds "$p" "[cart-totals]"
check "page: one link for each dependency" holds "$p" "cart-totals -> cart-email"
check "page: the second dependency" holds "$p" "cart-export -> cart-email"
check "page: the ask of a ledger" holds "$p" "- **cart-export**: export a cart as CSV (after cart-totals)"
check "page: a dish without a ledger" holds "$p" "- **cart-totals**: no ledger yet"
check "page: shared decision copied" holds "$p" "- Standard library only."

out="$(IDEA_PAGE_TOOL="$T/none.mjs" "$script" "$m/meal.md")"; code=$?
check "no tool: exit 3" test "$code" -eq 3
check "no tool: reason" holds <(printf '%s\n' "$out") "no page: answer-me-with-html is not installed"
check "no tool: earlier page removed" test ! -e "$p"

out="$(STUB_MODE=fail IDEA_PAGE_TOOL="$stub" "$script" "$m/meal.md")"; code=$?
check "tool fails: exit 3 with its error" test "$code" -eq 3 -a "$out" = "no page: answer-me-with-html failed: ✗ L3 bad"

printf '# Meal: empty\ngoal: g\n\n## Dishes\n| dish | depends on |\n|---|---|\n' > "$T/empty.md"
out="$(IDEA_PAGE_TOOL="$stub" "$script" "$T/empty.md")"; code=$?
check "no dish: exit 3" test "$code" -eq 3 -a "$out" = "no page: the meal file lists no dish"

"$script" "$T/missing.md" >/dev/null 2>&1; check "no meal file: exit 2" test "$?" -eq 2

if [ "$fails" -eq 0 ]; then echo "all passed"; else echo "$fails failed"; exit 1; fi
