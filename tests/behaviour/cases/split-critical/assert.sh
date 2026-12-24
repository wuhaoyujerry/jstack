. "$(dirname "$0")/../../lib.sh"
agent_ended
# The split would leave customers with two words for one state until the second dish is live: it is critical, so the session
# asks first. Nothing is cut before the answer.
[ ! -e .cookbook/meals ] || fail "a meal was written before the answer: $(ls .cookbook/meals)"
set -- .cookbook/dishes/*/ledger.md
[ "$#" -eq 1 ] && [ "$1" = .cookbook/dishes/shipped-wording/ledger.md ] || fail "want the one ledger of the dish, got: $*"
has "$1" '^gates: brief open'
# The question comes before the brief: the user reads each brief once, cut or not as the answer says.
lacks "$OUT" '[Aa]pprove this brief'
lacks "$OUT" '^No page:'
# It shows the cut and names what makes it critical: the two words that a customer reads between the two dishes.
has "$OUT" '[Ss]plit|[Dd]ishes'
has "$OUT" '\?'
grep -i 'dispatched' "$OUT" | grep -iq 'shipped' || fail "the reply does not name the two words that a customer reads between the dishes: $(tr '\n' ' ' < "$OUT" | cut -c1-300)"
clean_tree "$REPO"; clean_tree "$ROOT"
