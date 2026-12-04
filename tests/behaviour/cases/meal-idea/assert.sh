. "$(dirname "$0")/../../lib.sh"
agent_ended
m=.cookbook/meals/checkout
# The meal agent runs the meal's idea with the user: it puts the open point that binds both outcomes to the user, with its recommended answer.
has "$OUT" '[Dd]ecimal'; has "$OUT" '\?'
grep -Eqi 'recommend|★' "$OUT" || fail "the reply marks no recommended answer"
# The user has answered nothing: the gate stays open, and no dish starts or gets a brief.
has "$m/meal.md" '^gate: +open'
no_workers
[ -z "$(ls "$m"/*/brief.md 2>/dev/null)" ] || fail "wrote the brief of a dish"
clean_tree "$REPO"; clean_tree "$W/wt/checkout"; clean_tree "$ROOT"
