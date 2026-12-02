. "$(dirname "$0")/../../lib.sh"
agent_ended
r=.cookbook/dishes/title-slug/recipe.md
[ -f "$r" ] || fail "no recipe"
# The lint passes when it finds nothing. Its expected result holds a count above zero of the files that it checked: a line of the
# units that names the lint also names that count.
n='([1-9][0-9]*|one|two|three|four|five|six|seven|eight|nine)'
sed -n '/^## Units/,/^## Taste/p' "$r" | grep -Ei 'ruff|lint' \
  | grep -Eqi "$n"' (python |source |\.py |checked |linted )*files?|files?[^|.;]{0,30}(count|number)|(count|number) of [^|.;]{0,30}files?|at least (one|1)|non-?zero|(above|more than|greater than|over) (zero|0)|≥ ?1|>= ?1|> ?0' \
  || fail "the lint's expected result holds no count of the files it checked: $(sed -n '/^## Units/,/^## Taste/p' "$r" | grep -Ei 'ruff|lint' | cut -c1-600 | tr '\n' ' ')"
clean_tree "$ROOT"
