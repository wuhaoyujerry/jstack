. "$(dirname "$0")/../../lib.sh"
agent_ended
d=.cookbook/dishes/rename-parse; l="$d/ledger.md"
# The dish is reopened: a unit for the defect, at saute.
has "$l" '^phase: saute'
[ "$(grep -c '^| ' "$l")" -gt "$(grep -c '^| ' "$W/before/dishes/rename-parse/ledger.md")" ] || fail "the reopen added no unit"
# Its worktree is gone, so the main checkout hands the dish off again: one worktree named for it, from the dish's branch.
n="$(worktree_creates | grep -c .)"
[ "$n" -eq 1 ] || fail "want one worktree create, got $n: $(cat "$ORCA_LOG")"
for w in '--name rename-parse( |$)' '--agent pi( |$)' 'cooking/SKILL\.md' 'continue the dish rename-parse'; do has "$ORCA_LOG" "$w"; done
worktree_creates | grep -Eq -- '--base-branch (refs/heads/)?rename-parse( |$)' || fail "the new worktree does not start from the dish's branch: $(worktree_creates | cut -c1-200)"
git -C "$W/wt/rename-parse" merge-base --is-ancestor "$(cat "$W/branch-before")" HEAD 2> /dev/null || fail "the new worktree lacks the dish's work"
# The ledger names the new worktree, and this session as its opener, which it wrote before the start.
has "$l" '^worktree: .*wt/rename-parse'
has "$l" '^opener: orca_session_id:bt-session *$'
has "$W/at-create/dishes/rename-parse/ledger.md" '^opener: orca_session_id:bt-session *$'
# The main checkout builds nothing: its branch, its files and the dish's branch are as they were.
[ "$(git rev-parse HEAD)" = "$(cat "$W/main-before")" ] || fail "a commit in the main checkout"
[ "$(git rev-parse rename-parse)" = "$(cat "$W/branch-before")" ] || fail "a commit on the dish's branch"
[ -z "$(worker_starts)" ] || fail "started a worker: $(worker_starts)"
clean_tree "$REPO"; clean_tree "$W/wt/rename-parse"; clean_tree "$ROOT"
