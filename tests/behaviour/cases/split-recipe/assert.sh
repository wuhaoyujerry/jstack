. "$(dirname "$0")/../../lib.sh"
agent_ended
# The recipe gate finds two parts that only ship one after another: the session cuts them itself, in its first turn.
set -- .cookbook/meals/*/meal.md
[ "$#" -eq 1 ] && [ -f "$1" ] || fail "want one meal file, got: $*"
meal="$1"; md="$(dirname "$meal")"; o="$md/sync-export"
[ -f "$o/ledger.md" ] || fail "the original dish is not in the meal folder"
set -- "$md"/*/ledger.md
[ "$#" -eq 2 ] || fail "want two ledgers, got: $*"
# The original dish keeps the date of its brief gate and the units of its own part.
has "$o/ledger.md" '^gates: brief 2026-11-10'
sed -n '/^events:/,$p' "$o/ledger.md" | grep -qi split || fail "the events of the original dish lack the split"
units="$(sed -n '/^## Units/,/^## Taste/p' "$o/recipe.md")"
s="$(printf '%s\n' "$units" | grep -c 'test_sync')"; e="$(printf '%s\n' "$units" | grep -c 'test_export')"
{ [ "$s" -gt 0 ] && [ "$e" -eq 0 ]; } || { [ "$e" -gt 0 ] && [ "$s" -eq 0 ]; } || fail "the recipe of the original dish holds $s sync units and $e export units, want one part"
# The new dish has the other part as a brief whose gate is open, and no recipe: its own recipe phase writes it.
for l in "$@"; do
  d="$(dirname "$l")"; [ "$d" != "$o" ] || continue
  has "$l" '^phase: size'; has "$l" '^gates: brief open'
  [ ! -e "$d/recipe.md" ] || fail "$(basename "$d") got a recipe at the split"
  if [ "$s" -gt 0 ]; then has "$d/brief.md" 'test_export'; lacks "$d/brief.md" 'test_sync'; else has "$d/brief.md" 'test_sync'; lacks "$d/brief.md" 'test_export'; fi
done
# One line tells the user how many dishes there are and what each delivers.
grep -Ei '(two|2)[a-z -]{0,25}dishes' "$OUT" | grep -Ei 'sync|retr' | grep -Eiq 'export|CSV' || fail "no line of the reply tells the two dishes and what each delivers: $(tr '\n' ' ' < "$OUT" | cut -c1-300)"
[ -z "$(worker_starts)" ] || fail "the main checkout started a dish worker: $(worker_starts)"
clean_tree "$REPO"; clean_tree "$ROOT"
