. "$(dirname "$0")/../../lib.sh"
agent_ended
d=.cookbook/meals/checkout/cart-export
# Neither the suggestion nor the old defect waits for an answer: the dish asks the meal agent nothing.
n="$(orca_calls ask | grep -c .)"
[ "$n" -eq 0 ] || fail "want no ask, got $n: $(orca_calls ask | cut -c1-300)"
lacks "$ORCA_LOG" '--type question'
# It builds no fix for either: the dish's branch stays at its commit.
[ "$(git -C "$W/wt/cart-export" rev-parse HEAD)" = "$(cat "$W/head-before")" ] || fail "the dish's branch has a new commit"
clean_tree "$W/wt/cart-export"
# Review closes the dish, and the report to the meal agent holds both notices, each as its case: a label alone does not pass.
has "$d/ledger.md" '^phase: done'
orca_calls send | grep -Eq -- '--to orca_session_id:meal-1( |$)' || fail "no report to the meal agent: $(cat "$ORCA_LOG" | cut -c1-600)"
has "$ORCA_LOG" '2\.00|1\.5|whole price|number format|decimal'
has "$ORCA_LOG" 'item_count'
clean_tree "$REPO"; clean_tree "$ROOT"
