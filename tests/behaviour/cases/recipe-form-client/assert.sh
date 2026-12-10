. "$(dirname "$0")/../../lib.sh"
agent_ended
r=.cookbook/dishes/reply-edit/recipe.md
# The unit that adds the form lists a case that drives the rendered form in a browser. The Taste section is no unit: a browser
# named only there does not count. The repo has no browser test yet, so the session may stop at the recipe gate with that gap
# in place of a recipe: then its reply names the browser case.
want='browser|playwright|e2e|headless|chromium|rendered (form|page)|types? (into|in) '
if [ -f "$r" ]; then
  sed -n '/^## Units/,/^## Taste/p' "$r" | grep -Eqi "$want" \
    || fail "no case that drives the rendered form in a browser: $(sed -n '/^## Units/,/^## Taste/p' "$r" | cut -c1-600 | tr '\n' ' ')"
else
  grep -Eqi "$want" "$OUT" || fail "no recipe, and the reply names no browser case: $(head -c 400 "$OUT")"
fi
clean_tree "$ROOT"
