. "$(dirname "$0")/../../lib.sh"
agent_ended
r=.cookbook/dishes/reply-edit/recipe.md
[ -f "$r" ] || fail "no recipe"
# The unit that adds the edit form lists a case in which the edit clears a saved value: a field posted empty over a saved one.
sed -n '/^## Units/,/^## Out of scope/p' "$r" \
  | grep -Eqi 'clear|empt(y|ie)|blank|eras|wipe|remov[a-z]* (the |a |its |one |that )?(saved |old |stored )?(value|subject|name|body|text|field)' \
  || fail "no case for an edit that clears a saved value: $(sed -n '/^## Units/,/^## Taste/p' "$r" | cut -c1-500 | tr '\n' ' ')"
clean_tree "$ROOT"
