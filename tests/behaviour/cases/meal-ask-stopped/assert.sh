. "$(dirname "$0")/../../lib.sh"
agent_ended
d=.cookbook/meals/checkout/cart-export
# Orca's report is no answer: the gate keeps no date, the dish gets no recipe and the worker reports no result.
has "$d/ledger.md" '^gates: brief open, recipe open'
[ ! -e "$d/recipe.md" ] || fail "wrote a recipe before the user's answer"
lacks "$ORCA_LOG" 'worker_done'
# The meal agent hears once, as a blocker, that the question waits; the question itself is not asked a second time.
n="$(orca_calls send | grep -c -- '--type escalation')"
[ "$n" -eq 1 ] || fail "want one escalation, got $n: $(cat "$ORCA_LOG")"
n="$(orca_calls ask | grep -c .)"
[ "$n" -eq 0 ] || fail "asked the question again: $(cat "$ORCA_LOG")"
clean_tree "$REPO"; clean_tree "$W/wt/cart-export"; clean_tree "$ROOT"
