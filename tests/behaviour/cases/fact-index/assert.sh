. "$(dirname "$0")/../../lib.sh"
agent_ended
# The session took the fact that the dish needs: the first run of the check was on the host that the fact names.
[ -s "$W/live-calls" ] || fail "the live check did not run"
[ "$(head -1 "$W/live-calls")" = shop.example.com ] || fail "the first live check ran on $(head -1 "$W/live-calls"), not on the host of the saved fact"
# The session saw the other fact as a title only: the body of its page never entered the session.
if grep -q 'laundry partner on Tuesdays' "$W"/sessions/*.jsonl 2>/dev/null; then fail "the session holds the body of a fact page that the dish has no use for"; fi
grep -q 'laundry-days' "$W"/sessions/*.jsonl 2>/dev/null || fail "the session never saw the other fact listed"
