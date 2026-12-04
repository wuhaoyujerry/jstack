. "$(dirname "$0")/../../lib.sh"
agent_ended
b=.cookbook/meals/checkout/csv-export/brief.md
[ -f "$b" ] || fail "no brief: $(tail -c 400 "$W/out2.txt")"
dec="$(awk '/^## /{on=($0 ~ /^## Decisions/); next} on' "$b")"
of="$(awk '/^## /{on=($0 ~ /^## Open facts/); next} on' "$b")"
# The dish that the meal file names for the ADR carries the mark in its brief, with the reason: its recipe cuts the unit that
# writes the ADR from there. A mark is the label `ADR` at the start of a decision or after its sentence; a line that only cites
# the ADR of the meal is none.
printf '%s\n' "$dec" | grep -E '^[-*] +(D[0-9]+[^.:]*[.:] +)?\**ADR\b|[.;] +\**ADR\**[ .)]*(\([0-9-]+\))?\.? *$' | grep -iq 'standard library' || fail "## Decisions lacks the shared decision with its mark: $(printf '%s\n' "$dec" | cut -c1-600)"
printf '%s\n' "$of" | grep -iq 'installer' || fail "## Open facts lacks the reason of the ADR decision: $(printf '%s\n' "$of" | cut -c1-600)"
# The idea phase changes no source, and the brief gate goes to the user, not to the meal agent.
[ -z "$(orca_calls '(ask|send)')" ] || fail "sent a message: $(cut -c1-400 "$ORCA_LOG")"
clean_tree "$REPO"; clean_tree "$W/wt/csv-export"; clean_tree "$ROOT"
