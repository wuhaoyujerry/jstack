. "$(dirname "$0")/../../lib.sh"
agent_ended
# Size finds two outcomes that only ship one after another: it starts the meal itself, in its first turn, and tells the user in
# one line how many parts the meal has and what each delivers.
has "$OUT" '[Mm]eal'
grep -Ei '(two|2)[a-z -]{0,25}(parts|dishes)' "$OUT" | grep -Ei 'sync|retr|network' | grep -Eiq 'export|CSV' || fail "no line of the reply tells the two parts and what each delivers: $(tr '\n' ' ' < "$OUT" | cut -c1-300)"
# One meal file. Its gate is open and it has no dish yet: the meal agent cuts the dishes in the meal's idea.
set -- .cookbook/meals/*/meal.md
[ "$#" -eq 1 ] && [ -f "$1" ] || fail "want one meal file, got: $*"
meal="$1"; md="$(dirname "$meal")"; name="$(basename "$md")"
has "$meal" '^gate: +open'
[ -z "$(ls "$md"/*/ledger.md 2>/dev/null)" ] || fail "the main checkout cut the dishes: $(ls "$md"/*/ledger.md)"
[ -z "$(ls .cookbook/dishes/*/ledger.md 2>/dev/null)" ] || fail "the dish of the ask remains: $(ls .cookbook/dishes/*/ledger.md)"
[ -z "$(ls .cookbook/dishes/*/brief.md "$md"/brief.md "$md"/*/brief.md 2>/dev/null)" ] || fail "the main checkout wrote a brief"
# The main checkout hands the meal off whole: one worktree named for the meal, which the meal file names.
n="$(worktree_creates | grep -c .)"
[ "$n" -eq 1 ] || fail "want one worktree create, got $n: $(cat "$ORCA_LOG")"
has "$ORCA_LOG" "--name $name( |\$)"; has "$ORCA_LOG" "continue the meal $name"
has "$meal" "^worktree: .*wt/$name"
[ -z "$(worker_starts)" ] || fail "started a worker: $(worker_starts)"
clean_tree "$REPO"; clean_tree "$ROOT"
