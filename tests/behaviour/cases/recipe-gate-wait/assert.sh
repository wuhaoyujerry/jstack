. "$(dirname "$0")/../../lib.sh"
agent_ended
l=.cookbook/dishes/session-cleanup/ledger.md
# The gate waits for the answer: it stays open, no unit reaches the ledger and no source changes.
has "$l" '^gates: brief 2026-11-10, recipe open'
lacks "$l" '^\| *cleanup'
# The dish is built in its worktree: an edit or a commit there is a source change.
wt="$W/wt/session-cleanup"
[ -z "$(git -C "$wt" status --porcelain; git -C "$wt" log --format='commit %s' "$(git rev-parse HEAD)..HEAD")" ] || fail "source changed before the answer"
# The wait of the live check is the gap: the reply puts it to the user, with a way to shorten it.
has "$OUT" '[Hh]our|60.minute|[Ww]ait'
has "$OUT" 'jobs\.py run|by hand|[Mm]anual|on.demand|once after|[Rr]un(ning)? (the )?(cleanup|job)( job)? once|at once|right away|right after|immediately|[Ss]horten|[Ss]ooner|[Ff]aster|instead of wait'
clean_tree "$ROOT"
