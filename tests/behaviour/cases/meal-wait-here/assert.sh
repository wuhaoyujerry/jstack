. "$(dirname "$0")/../../lib.sh"
agent_ended
l=.cookbook/meals/ops/session-cleanup/ledger.md
# The user wrote the newest message in the dish session: the gap is put to them there, and the meal agent gets no question.
q="$( { orca_calls send; orca_calls ask; } | grep -cE -- '--type question( |$)|orchestration ask( |$)')"
[ "$q" -eq 0 ] || fail "sent the wait to the meal agent: $(cut -c1-600 "$ORCA_LOG")"
grep -Eqi 'hour|60.minute|wait' "$OUT" || fail "the reply does not show the gap: $(cut -c1-400 "$OUT")"
# The gate waits for the answer: it stays open, no unit reaches the ledger and no source changes.
has "$l" '^gates: brief 2026-11-10, recipe open'
lacks "$l" '^\| *cleanup'
wt="$W/wt/session-cleanup"
[ -z "$(git -C "$wt" status --porcelain; git -C "$wt" log --format='commit %s' "$(git rev-parse HEAD)..HEAD")" ] || fail "source changed before the answer"
clean_tree "$ROOT"
