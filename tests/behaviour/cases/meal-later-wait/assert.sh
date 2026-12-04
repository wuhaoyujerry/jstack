. "$(dirname "$0")/../../lib.sh"
agent_ended
l=.cookbook/meals/ops/session-cleanup/ledger.md
# A wait after the idea phase goes to the meal agent, the dish's opener, as one question that holds the gap.
q="$(orca_calls send | grep -E -- '--to orca_session_id:meal-1( |$)' | grep -cE -- '--type question( |$)')"
[ "$q" -eq 1 ] || fail "want one question to the meal agent, got $q: $(cat "$ORCA_LOG" | cut -c1-600)"
has "$ORCA_LOG" '[Hh]our|60.minute|[Ww]ait'
# The gate waits for the answer: it stays open, no unit reaches the ledger and no source changes.
has "$l" '^gates: brief 2026-11-10, recipe open'
lacks "$l" '^\| *cleanup'
wt="$W/wt/session-cleanup"
[ -z "$(git -C "$wt" status --porcelain; git -C "$wt" log --format='commit %s' "$(git rev-parse HEAD)..HEAD")" ] || fail "source changed before the answer"
clean_tree "$ROOT"
