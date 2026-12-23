# The meal-idea fixture with another open point: whether the two outcomes may use packages outside the standard library. The user's
# second message settles it with a reason that makes it worth an ADR, names the two dishes and approves the meal.
. "$(dirname "$0")/../../fixtures/meal-idea.sh"
awk '/^goal:/ { $0 = "goal: an operator can export a cart as CSV and email a cart summary; whether both may use packages outside the standard library is undecided" } { print }' "$m/meal.md" > "$m/meal.md.new" && mv "$m/meal.md.new" "$m/meal.md"
grep -q 'standard library is undecided' "$m/meal.md"
rm -rf "$W/before" && cp -R .cookbook "$W/before"
