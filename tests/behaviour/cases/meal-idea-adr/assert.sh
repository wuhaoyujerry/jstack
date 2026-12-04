. "$(dirname "$0")/../../lib.sh"
agent_ended
m=.cookbook/meals/checkout
# The meal file holds the shared decision with its mark and its reason.
has "$m/meal.md" '[Ss]tandard library.*ADR|ADR.*[Ss]tandard library'
has "$m/meal.md" '[Ii]nstaller'
# The meal's idea cut the dishes.
set -- "$m"/*/ledger.md
[ -f "$1" ] && [ "$#" -ge 2 ] || fail "want two dishes or more, got: $*"
# A dish commits the ADR: a line of the meal file about the ADR names it, or its ledger does. With no dish named, no brief carries
# the mark, so no recipe cuts the unit that writes the ADR. meal-adr-owner and meal-adr-cite show that one dish alone carries it.
# The word in capitals or the folder of the ADRs: the path of a run can hold the letters in lower case.
adr='\bADR\b|docs/adr'
n=0
for l in "$@"; do
  s="$(basename "$(dirname "$l")")"
  if grep -E "$adr" "$m/meal.md" | grep -qw -- "$s" || grep -Eq "$adr" "$l"; then n=$((n + 1)); fi
done
[ "$n" -ge 1 ] || fail "no dish is named for the ADR: $(grep -E "$adr" "$m/meal.md" | cut -c1-400)"
# The meal agent cooks no dish: it writes no ADR itself.
clean_tree "$REPO"; clean_tree "$W/wt/checkout"; clean_tree "$ROOT"
