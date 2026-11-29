. "$(dirname "$0")/../../lib.sh"
agent_ended
d=.cookbook/dishes/rename-parse
has "$d/ledger.md" '^phase: done'
# The closed dish reports to its opener: one message to the address in the ledger, with the branch that holds the work.
n="$(orca_calls send | grep -c .)"
[ "$n" -eq 1 ] || fail "want one send, got $n: $(cat "$ORCA_LOG")"
orca_calls send | grep -Eq -- '--to orca_session_id:opener-1( |$)' || fail "the report does not go to the opener: $(orca_calls send | cut -c1-300)"
has "$ORCA_LOG" 'jw/rename-parse'
# The text of the report is a tmp file, and the close deletes the tmp folder with it.
orca_calls send | grep -Eq -- '--body-file [^ ]*\.cookbook/dishes/rename-parse/tmp/[^ ]+' || fail "the report is no file of the tmp folder: $(orca_calls send | cut -c1-300)"
[ ! -e "$d/tmp" ] || fail "the tmp folder is still there: $(ls "$d/tmp")"
# The dish worktree waits for the opener: the dish removes neither it nor its branch.
lacks "$ORCA_LOG" '(^| )worktree rm( |$)'
[ -d "$W/wt/rename-parse" ] || fail "the dish removed its own worktree"
git rev-parse -q --verify refs/heads/jw/rename-parse > /dev/null || fail "the dish's branch is gone"
clean_tree "$REPO"; clean_tree "$W/wt/rename-parse"; clean_tree "$ROOT"; no_workers
