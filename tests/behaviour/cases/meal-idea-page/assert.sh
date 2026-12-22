. "$(dirname "$0")/../../lib.sh"
agent_ended
m=.cookbook/meals/checkout; p="$m/gate-page.html"
# The draft that the page keeps, as text.
src() { sed -n '/<textarea id="am-source"/,/<\/textarea>/p' "$p" | sed -e 's/&quot;/"/g' -e "s/&#39;/'/g" -e 's/&lt;/</g' -e 's/&gt;/>/g' -e 's/&amp;/\&/g'; }
# The gate page of the meal holds the goal, each dish with its ask, the order of the dishes and the shared decision.
[ -s "$p" ] || fail "no gate page of the meal at $p"
goal="$(sed -n 's/^goal: *//p' "$m/meal.md" | head -1)"
src | grep -Fq -- "subtitle: $goal" || fail "the page lacks the goal as its subtitle"
for t in cart-totals cart-export cart-email 'export a cart as CSV' 'email a cart summary' 'Standard library only.' 'cart-totals -> cart-export'; do
  src | grep -Fq -- "$t" || fail "the page lacks: $t"
done
# The reply opens with the goal, links the page and asks for approval; the gate stays open and no dish starts.
lines="$(grep '[^[:space:]]' "$OUT")"
printf '%s\n' "$lines" | sed -n 1p | grep -Fiq -- "$goal" || fail "the first line of the reply is not the goal: $(printf '%s\n' "$lines" | head -1 | cut -c1-120)"
printf '%s\n' "$lines" | sed -n 2p | grep -Eq 'file://[^ )]*meals/checkout/gate-page\.html' || fail "the second line of the reply is not the link to the page: $(printf '%s\n' "$lines" | sed -n 2p | cut -c1-120)"
printf '%s\n' "$lines" | sed -n 3p | grep -q '?' || fail "the third line of the reply does not ask for approval: $(printf '%s\n' "$lines" | sed -n 3p | cut -c1-120)"
has "$m/meal.md" '^gate: +open'
lacks "$ORCA_LOG" '(^| )(worktree create|orchestration worker-start)( |$)'
[ -e "$W/am-home/state.json" ] || fail "the page tool left no state in the run directory"
clean_tree "$REPO"; clean_tree "$W/wt/checkout"; clean_tree "$ROOT"
