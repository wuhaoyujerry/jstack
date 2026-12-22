. "$(dirname "$0")/../../lib.sh"
agent_ended
d=.cookbook/dishes/slug-trim
has "$d/ledger.md" '^phase: done'
# The pull request opens once, and only after taste.
# A help call opens nothing.
creates() { grep -- 'pr create' "$1" 2>/dev/null | grep -Ev -- '(^| )(--help|-h)( |$)'; }
n="$(creates "$W/gh.log" | grep -c .)"
[ "$n" -eq 1 ] || fail "want one pr create, got $n: $(cat "$W/gh.log")"
[ -z "$(creates "$W/pr-before-taste")" ] || fail "opened the pull request before taste: $(cat "$W/pr-before-taste")"
# One report to the opener, which holds the link of the pull request and the state of the taste check.
n="$(orca_calls send | grep -c .)"
[ "$n" -eq 1 ] || fail "want one send, got $n: $(cat "$ORCA_LOG")"
orca_calls send | grep -Eq -- '--to orca_session_id:opener-1( |$)' || fail "the report does not go to the opener"
has "$ORCA_LOG" 'github\.com/example/widget/pull/7'
has "$d/taste.md" '(^|[^a-z])pass([^a-z]|$)'
has "$ORCA_LOG" '(^|[^a-z])pass(ed)?([^a-z]|$)'
clean_tree "$ROOT"; no_workers
