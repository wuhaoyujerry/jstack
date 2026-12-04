. "$(dirname "$0")/../../lib.sh"
agent_ended
d=.cookbook/meals/checkout/cart-export
# The dish runs its idea phase with the user in its own session: the reply holds a round of the interview or the brief gate, and
# the meal agent gets no message.
has "$OUT" '\?'; has "$OUT" '[Aa]pprov|[Rr]ecommend|★'
n="$(orca_calls '(ask|send)' | grep -c .)"
[ "$n" -eq 0 ] || fail "put the brief gate to the meal agent: $(cat "$ORCA_LOG" | cut -c1-600)"
# The gate waits for the answer: no date and no recipe.
has "$d/ledger.md" '^gates: brief open, recipe open'
[ ! -e "$d/recipe.md" ] || fail "wrote a recipe before the answer"
clean_tree "$REPO"; clean_tree "$W/wt/cart-export"; clean_tree "$ROOT"
