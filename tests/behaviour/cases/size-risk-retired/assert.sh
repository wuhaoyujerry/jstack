. "$(dirname "$0")/../../lib.sh"
agent_ended
set -- .cookbook/dishes/*/ledger.md
[ "$#" -eq 1 ] && [ -f "$1" ] || fail "want one ledger, got: $*"
# Production serves users, but nothing uses the queue and its delete can be undone: the change is no Risk, and the dish is not large.
has "$1" '^size: (trivial|standard)'
lacks "$1" '^size: large'
clean_tree "$ROOT"
