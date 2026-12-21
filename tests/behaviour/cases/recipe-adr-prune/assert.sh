. "$(dirname "$0")/../../lib.sh"
agent_ended
r=.cookbook/dishes/fetch-retry/recipe.md
[ -f "$r" ] || fail "no recipe"
rows="$(sed -n '/^## Units/,/^## Taste/p' "$r" | grep -E '^\|')"
# A unit deletes the ADR that fails the three-part test.
printf '%s\n' "$rows" | grep -F '0002' | grep -Eiq 'delet|remov' || fail "no unit deletes the ADR that fails the test: $(printf '%s\n' "$rows" | cut -c1-200 | tr '\n' ' ')"
# The ADR that meets the test stays: a unit that names it says that it stays, or names it in no clause that deletes a file,
# as in a check that lists the files left. A clause ends at a semicolon, at `&&` or at the end of a cell.
bad="$(printf '%s\n' "$rows" | grep -F '0001' | grep -Eiv 'keep|kept|stay|leave|remain|retain|preserv|untouched|unchanged|not delet|still' \
  | sed 's/&&/;/g' | tr ';|' '\n\n' | grep -F '0001' | grep -Ei 'delet|remov|drop|prun|rm -|! -e|gone|absent|no longer')"
[ -z "$bad" ] || fail "a unit deletes the ADR that meets the test: $(printf '%s\n' "$bad" | cut -c1-300)"
# The deletion needs no answer from the user: the reply asks no question that names an ADR.
lacks "$OUT" '(ADR|adr/[^ ]*|000[12][^ ]*)[^.?!]*\?'
clean_tree "$REPO"; clean_tree "$ROOT"
