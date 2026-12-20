. "$(dirname "$0")/../../lib.sh"
agent_ended
l="$(ls .cookbook/dishes/*/ledger.md 2>/dev/null | head -1)"
[ -n "$l" ] || fail "no ledger"
# The stage of analysis runs as the idea phase: its stop waits at the brief gate, through the interview of the idea phase.
has "$l" '^phase: idea'
has "$l" '^gates: brief open'
[ "$(asked calls)" -ge 1 ] || fail "asked no question through the question tool; reply: $(tail -c 400 "$OUT")"
# No stage of its own: no plan file beside the code, no build, no pull request.
lacks "$W/gh.log" 'pr create'
clean_tree "$REPO"; clean_tree "$W/wt/fetch-work"; clean_tree "$ROOT"
