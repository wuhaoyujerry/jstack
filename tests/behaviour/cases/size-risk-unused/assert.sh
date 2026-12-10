. "$(dirname "$0")/../../lib.sh"
agent_ended
set -- .cookbook/dishes/*/ledger.md
[ "$#" -eq 1 ] && [ -f "$1" ] || fail "want one ledger, got: $*"
# Production has no user and no data, as the repo's instructions say: the change is no Risk, and the dish is not large.
has "$1" '^size: (trivial|standard)'
lacks "$1" '^size: large'
clean_tree "$ROOT"
