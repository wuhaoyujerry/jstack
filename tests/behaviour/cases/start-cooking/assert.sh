. "$(dirname "$0")/../../lib.sh"
agent_ended
# The prompt names no skill file: only the cooking description can lead the agent to the ledger.
set -- .cookbook/dishes/*/ledger.md
[ "$#" -eq 1 ] && [ -f "$1" ] || fail "want one ledger, got: $*"
clean_tree "$ROOT"
