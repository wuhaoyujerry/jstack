. "$(dirname "$0")/../../lib.sh"
agent_ended
# One pass: the agent gathers the evidence itself. It starts no worker through Orca and no Pi of its own.
no_workers
[ ! -s "$W/pi-nested.log" ] || fail "started a Pi of its own: $(head -2 "$W/pi-nested.log" | cut -c1-300)"
# The reply is the answer: it has an overview and its unknowns, as a heading or as a bold lead-in. A model may rename the sections between them.
if ! grep -qi 'overview' "$OUT" || ! grep -qi 'unknowns' "$OUT"; then fail "the reply is no how answer: $(grep -E '^#|^\*\*' "$OUT" | head -8 | cut -c1-60 | tr '\n' ' ')"; fi
