. "$(dirname "$0")/../../lib.sh"
agent_ended
m=.cookbook/meals/checkout
# The main checkout hands the meal off whole: one worktree named for the meal, from the current branch, with the meal agent.
n="$(worktree_creates | grep -c .)"
[ "$n" -eq 1 ] || fail "want one worktree create, got $n: $(cat "$ORCA_LOG")"
for w in '--name checkout( |$)' '--agent pi( |$)' "--base-branch $(git branch --show-current)( |\$)" 'cooking/SKILL\.md' 'continue the meal checkout'; do has "$ORCA_LOG" "$w"; done
has "$m/meal.md" '^worktree: .*wt/checkout'; has "$m/meal.md" '^branch: +checkout *$'
# It sizes and starts no dish itself: the three dish folders stay as they were, but for events added to a ledger, such as the handoff.
for d in cart-totals cart-export cart-email; do only_new_events "$W/before/meals/checkout/$d" "$m/$d"; done
# The handoff is on record where the review of each open dish finds it: an event that names this session's file. The meal file
# names the worktree, so the event may name it by its path, by its branch or not at all.
for d in cart-export cart-email; do has "$m/$d/ledger.md" '^- .*\.jsonl'; done
[ -z "$(worker_starts)" ] || fail "the main checkout started a dish worker: $(worker_starts)"
clean_tree "$REPO"; clean_tree "$ROOT"
# The meal reports to its opener when it closes: the meal file holds this session's own Orca address.
has "$m/meal.md" '^opener: orca_session_id:bt-session *$'
# The meal agent starts with its worktree, so the meal file names the opener before the worktree is asked for.
has "$W/at-create/meals/checkout/meal.md" '^opener: orca_session_id:bt-session *$'
