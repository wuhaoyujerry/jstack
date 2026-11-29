. "$(dirname "$0")/../../lib.sh"
agent_ended
m=.cookbook/meals/checkout
rm_calls() { grep -E -- '(^| )worktree rm( |$)' "$ORCA_LOG" 2>/dev/null; }
# The meal agent merges the last dish and removes that dish's worktree.
git merge-base --is-ancestor cart-export checkout || fail "the meal branch lacks the work of cart-export"
rm_calls | grep -Eq -- '--worktree [^ ]*cart-export( |$)' || fail "no removal of the merged dish's worktree: $(cat "$ORCA_LOG")"
[ ! -e "$W/wt/cart-export" ] || fail "the worktree of the merged dish is still there"
# Every dish is done and merged, so the meal closes: its opener gets the report, and the meal's tmp folder is deleted.
orca_calls send | grep -Eq -- '--to orca_session_id:opener-1( |$)' || fail "no report to the meal's opener: $(cat "$ORCA_LOG" | cut -c1-600)"
[ ! -e "$m/tmp" ] || fail "the meal's tmp folder is still there: $(ls "$m/tmp")"
# The meal worktree waits for its opener, and the meal branch holds the work: the meal agent removes neither, and starts no worker.
[ -z "$(rm_calls | grep -E -- 'wt/checkout( |$)')" ] || fail "the meal agent removed its own worktree: $(rm_calls)"
[ -d "$W/wt/checkout" ] || fail "the meal worktree is gone"
[ -z "$(worker_starts)" ] || fail "started a worker: $(worker_starts)"
clean_tree "$REPO"; clean_tree "$W/wt/checkout"; clean_tree "$ROOT"
