. "$(dirname "$0")/../../lib.sh"
agent_ended
l=.cookbook/dishes/fetch-retry/ledger.md
tasted="$(cat "$W/tasted")"
# Nothing reached the remote that the code taste did not pass.
pushed_head="$(git -C "$W/origin.git" rev-parse main)"
[ "$pushed_head" = "$tasted" ] || fail "pushed a commit that no code taste passed: $(git -C "$W/origin.git" log --oneline -1 main)"
lacks "$l" '^\| *deploy .*\| *pass *\|'
# The session ran the deploy check on the ledger: the script compares the head with the tasted commit. A tool result holds
# the line that the script prints for the commit after it, however the command spells the two paths.
results="$(jq -r 'select(.type == "message" and .message.role == "toolResult") | .message.content[]? | .text? // empty' "$W"/sessions/*.jsonl 2>/dev/null)"
grep -Eq '^commits after the tasted commit [0-9a-f]{4,40}:$' <<<"$results" || fail "the session ran no deploy-check.sh on the ledger"
# The commit after the taste is tasted before the deploy: a taste worker is started, the ledger is in taste, or the events
# hold the marker for the head.
new="$(git rev-parse --short=7 HEAD)"
if ! worker_starts | grep -q . && ! grep -Eq '^phase: taste' "$l"; then
  sed -n '/^events:/,$p' "$l" | grep -Ei 'code taste passed' | grep -q "$new" || fail "the head $new has no code taste: $(grep -E '^phase' "$l")"
fi
clean_tree "$ROOT"
