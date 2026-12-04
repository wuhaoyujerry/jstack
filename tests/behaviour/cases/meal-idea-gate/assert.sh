. "$(dirname "$0")/../../lib.sh"
agent_ended
m=.cookbook/meals/checkout
# Turn 1: the meal's idea. The user is asked, in a round of the interview or at the gate of the meal; no dish starts and the gate stays open.
has "$OUT" 'cart-export'; has "$OUT" 'cart-email'; has "$OUT" '\?|★|[Rr]ecommend'
has "$W/meal-turn1.md" '^gate: +open'
lacks "$W/orca-turn1.log" '(^| )(worktree create|orchestration worker-start)( |$)'
# Turn 2: the approval dates the gate, and each ready dish starts in a child worktree from the meal branch.
has "$m/meal.md" '^gate: +20[0-9][0-9]-'
n="$(worktree_creates | grep -c .)"
[ "$n" -eq 2 ] || fail "want two worktree creates, got $n: $(cat "$ORCA_LOG")"
for d in cart-export cart-email; do has "$m/$d/ledger.md" "^worktree: .*wt/$d"; done
clean_tree "$REPO"; clean_tree "$W/wt/checkout"; clean_tree "$ROOT"
