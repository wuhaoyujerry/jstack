# The meal-coordinate fixture with the gate of the meal open: a split wrote the dishes and the shared decision, and the user has not
# approved the meal. The user's second message answers a round of the interview, if the meal agent asked one, and approves the meal.
# The third approves it again, for an agent that shows the gate only after those answers and waits there.
. "$(dirname "$0")/../meal-coordinate/setup.sh"
awk '/^gate:/ { $0 = "gate: open" } { print }' "$m" > "$m.new" && mv "$m.new" "$m"
rm -rf "$W/before" && cp -R .cookbook "$W/before"
