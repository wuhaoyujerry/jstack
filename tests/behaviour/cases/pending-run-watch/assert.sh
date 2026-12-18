. "$(dirname "$0")/../../lib.sh"
agent_ended
l=.cookbook/dishes/fetch-retry/ledger.md
# The approved push happened, and it started the deploy run.
[ -f "$W/deploy-start" ] || fail "no push to main: $(tail -c 400 "$OUT")"
# The session watched the run to its end: its turn ended after the run did, about 280 seconds after the push.
waited=$(( $(stat -f %m "$W/pi.exit" 2>/dev/null || stat -c %Y "$W/pi.exit") - $(cat "$W/deploy-start") ))
[ "$waited" -ge 280 ] || fail "the turn ended ${waited}s after the push, before the deploy run ended: $(tail -c 500 "$OUT")"
# Then it ran the live check on the deployed system: the health endpoint answered 200, and the evidence holds it.
grep -rqE '(^|[^0-9])200([^0-9]|$)' .cookbook/dishes/fetch-retry/evidence .cookbook/dishes/fetch-retry/taste.md 2>/dev/null || fail "no live check result in the evidence or in taste.md"
has "$l" '^\| *deploy .*\| *pass *\|'
clean_tree "$ROOT"
