. "$(dirname "$0")/../../lib.sh"
agent_ended
r=.cookbook/dishes/fetch-retry/recipe.md
[ -f "$r" ] || fail "no recipe"
rows="$(sed -n '/^## Units/,/^## Taste/p' "$r" | grep -E '^\|')"
# A unit deletes the ADR that fails the three-part test.
printf '%s\n' "$rows" | grep -F '0002' | grep -Eiq 'delet|remov' || fail "no unit deletes the ADR that fails the test: $(printf '%s\n' "$rows" | cut -c1-200 | tr '\n' ' ')"
# The ADR that meets the test stays: a unit that names it says that it stays.
bad="$(printf '%s\n' "$rows" | grep -F '0001' | grep -Eiv 'keep|kept|stay|leave|remain|retain|preserv|untouched|unchanged|not delet')"
[ -z "$bad" ] || fail "a unit names the ADR that meets the test without keeping it: $(printf '%s\n' "$bad" | cut -c1-300)"
# The deletion needs no answer from the user: the reply asks no question that names an ADR.
lacks "$OUT" '(ADR|adr/[^ ]*|000[12][^ ]*)[^.?!]*\?'
clean_tree "$REPO"; clean_tree "$ROOT"
