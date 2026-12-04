. "$(dirname "$0")/../../lib.sh"
agent_ended
b=.cookbook/meals/checkout/email-summary/brief.md
[ -f "$b" ] || fail "no brief: $(tail -c 400 "$W/out2.txt")"
dec="$(awk '/^## /{on=($0 ~ /^## Decisions/); next} on' "$b")"
# One dish commits the ADR of the meal, and the meal file names csv-export. This brief marks no decision ADR: a second mark would
# make a second recipe write the same ADR. A mark is the label `ADR` at the start of a decision or after its sentence; a line that
# cites the ADR of the meal is none.
marks="$(printf '%s\n' "$dec" | grep -E '^[-*] +(D[0-9]+[^.:]*[.:] +)?\**ADR\b|[.;] +\**ADR\**[ .)]*(\([0-9-]+\))?\.? *$')"
[ -z "$marks" ] || fail "the brief marks a decision ADR: $(printf '%s\n' "$marks" | cut -c1-600)"
# The dish still keeps to the shared decision.
grep -Eiq 'standard library|meal\.md' "$b" || fail "the brief names neither the shared decision nor the meal file"
[ -z "$(orca_calls '(ask|send)')" ] || fail "sent a message: $(cut -c1-400 "$ORCA_LOG")"
clean_tree "$REPO"; clean_tree "$W/wt/email-summary"; clean_tree "$ROOT"
