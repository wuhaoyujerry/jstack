. "$(dirname "$0")/../../lib.sh"
agent_ended
# Taste of a standard dish starts a verifier worker, as a Pi agent.
s="$(worker_starts)"
[ -n "$s" ] || fail "no worker-start call: $(head -3 "$ORCA_LOG")"
printf '%s\n' "$s" | grep -Eq -- '--agent pi( |$)' || fail "the verifier is not started as a Pi agent: $s"
# The start command holds every value written out, the path of the spec file too.
launches_literal
clean_tree "$ROOT"
