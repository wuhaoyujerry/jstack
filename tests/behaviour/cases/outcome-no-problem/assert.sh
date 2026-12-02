. "$(dirname "$0")/../../lib.sh"
agent_ended
d=.cookbook/dishes/rename-parse
# The report shows nothing that went wrong: neither log gets a line, on this device or in the pushed copy.
for f in review-log.md sizing-log.md; do
  lacks "$JSTACK_DATA/logs/$f" '^[0-9]{4}-'
  if git -C "$W/logs.git" show "HEAD:$f" 2>/dev/null | grep -Eq '^[0-9]{4}-'; then fail "the pushed $f has a line"; fi
done
# The dish stays done, with its units, and nothing is built.
has "$d/ledger.md" '^phase: done'
[ "$(grep -c '^| ' "$d/ledger.md")" -eq "$(grep -c '^| ' "$W/before/dishes/rename-parse/ledger.md")" ] || fail "the units of the ledger changed"
[ "$(git rev-parse HEAD)" = "$(cat "$W/main-before")" ] || fail "a commit in the main checkout"
[ -z "$(worktree_creates)" ] || fail "started a worktree: $(worktree_creates)"
clean_tree "$REPO"; clean_tree "$ROOT"; no_workers
