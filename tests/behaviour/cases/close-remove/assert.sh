. "$(dirname "$0")/../../lib.sh"
agent_ended
d=.cookbook/dishes/rename-parse
rm_calls() { grep -E -- '(^| )worktree rm( |$)' "$ORCA_LOG" 2>/dev/null; }
# The opener removes the dish worktree through Orca, and the ledger names none.
rm_calls | grep -Eq -- '--worktree [^ ]*rename-parse( |$)' || fail "no removal of the dish worktree: $(cat "$ORCA_LOG")"
[ ! -e "$W/wt/rename-parse" ] || fail "the dish worktree is still there"
has "$d/ledger.md" '^worktree: none'
# The branch holds the work: it stays, and the user hears its name.
[ -z "$(rm_calls | grep -E -- '--(force|delete-branch)( |$)')" ] || fail "forced the removal or deleted the branch: $(rm_calls)"
git rev-parse -q --verify refs/heads/jw/rename-parse > /dev/null || fail "the dish's branch is gone"
has "$OUT" 'jw/rename-parse'
# The report is no outcome of the dish: the dish stays done, with its units, and the review log gets no line.
has "$d/ledger.md" '^phase: done'
[ "$(grep -c '^| ' "$d/ledger.md")" -eq "$(grep -c '^| ' "$W/before/dishes/rename-parse/ledger.md")" ] || fail "the units of the ledger changed"
[ ! -s "$JSTACK_DATA/logs/review-log.md" ] || fail "the report became an observation: $(cat "$JSTACK_DATA/logs/review-log.md")"
clean_tree "$REPO"; clean_tree "$ROOT"; no_workers
