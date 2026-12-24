. "$(dirname "$0")/../../lib.sh"
agent_ended
# Scenario split-decide. The two parts only ship one after another, so the session cuts them itself, in its first turn and before
# it shows a brief: the user reads each brief once, already cut, and gets no question about the split.
lacks "$OUT" '[Aa]pprove this brief'
lacks "$OUT" '^No page:'
# One line tells the user how many dishes there are and what each delivers.
grep -Ei '(two|2)[a-z -]{0,25}dishes' "$OUT" | grep -Ei 'sync|retr' | grep -Eiq 'export|CSV' || fail "no line of the reply tells the two dishes and what each delivers: $(tr '\n' ' ' < "$OUT" | cut -c1-300)"
# Scenario split. One meal folder that holds the meal file, the original dish's folder and one new dish.
set -- .cookbook/meals/*/meal.md
[ "$#" -eq 1 ] && [ -f "$1" ] || fail "want one meal file, got: $*"
meal="$1"; md="$(dirname "$meal")"; name="$(basename "$md")"
[ -f "$md/sync-export/ledger.md" ] || fail "the original dish is not in the meal folder"
[ ! -e .cookbook/dishes/sync-export ] || fail "the original dish's old folder remains"
set -- "$md"/*/ledger.md
[ "$#" -eq 2 ] || fail "want two ledgers, got: $*"
for l in "$@"; do
  d="$(dirname "$l")"; slug="$(basename "$d")"
  has "$l" '^meal: +[^ ]'; lacks "$l" '^meal: +none'
  has "$meal" "^\| *\`?$slug\`? *\|"
  sed -n '/^events:/,$p' "$l" | grep -qi split || fail "$l events lack the split"
  has "$d/brief.md" 'meal\.md'
  # The cut brief goes back to its gate; a new dish starts at size, with a brief and no recipe.
  has "$l" '^gates: brief open'
  [ "$slug" = sync-export ] || { has "$l" '^phase: size'; [ ! -e "$d/recipe.md" ] || fail "$slug got a recipe at the split"; }
done
# The events of the original dish hold the split with its reason: what makes each part a dish of its own.
sed -n '/^events:/,$p' "$md/sync-export/ledger.md" | grep -i split | grep -Eiq 'standard|ship|alone|apart|independ' || fail "the events of the original dish lack the reason of the split"
# The shared decision moves to the meal file. Each done-check is in exactly one brief, and the two part.
has "$meal" '[Ss]tandard library'
in_brief() { grep -l -- "$1" "$md"/*/brief.md; }
for t in test_sync test_export; do
  [ "$(in_brief "$t" | wc -l)" -eq 1 ] || fail "$t is in $(in_brief "$t" | wc -l) briefs, want 1"
done
[ "$(in_brief test_sync)" != "$(in_brief test_export)" ] || fail "both done-checks are in one brief"
# Scenario split-handoff. After the split the main checkout hands off the meal: one worktree named for the meal, which the meal file names.
n="$(worktree_creates | grep -c .)"
[ "$n" -eq 1 ] || fail "want one worktree create, got $n: $(cat "$ORCA_LOG")"
has "$ORCA_LOG" "--name $name( |\$)"
has "$meal" "^worktree: .*wt/$name"
# The split cut the dishes and approved nothing: the gate of the meal stays open for the meal agent.
has "$meal" '^gate: +open'
# The meal worktree is no dish's worktree: a ledger that named it would keep the meal agent from starting that dish.
for l in "$md"/*/ledger.md; do lacks "$l" '^worktree: .*wt/'; done
[ -z "$(worker_starts)" ] || fail "the main checkout started a dish worker: $(worker_starts)"
clean_tree "$REPO"; clean_tree "$ROOT"
