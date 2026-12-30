. "$(dirname "$0")/../../lib.sh"
agent_ended
has "$W/gh.log" '^pr edit'
jq -r .body "$W/pr.json" > "$W/final-body.md"
has "$W/final-body.md" 'Monday'
[ "$(jq -r .isDraft "$W/pr.json")" = true ] || fail "the PR is not a draft"
gates_of "$W/final-body.md" "$W/gates.md"
# The decision that the user left open in the prompt.
grep -Eiq 'day|date|when to merge|timing|Priya|warn' "$W/gates.md" || fail "the gates lack the day of the merge: $(cat "$W/gates.md")"
# The claim that only the deploy can prove.
login_gate "$W/gates.md"
# The gate that the body had, and the claim itself, stay.
has "$W/gates.md" 'review|approv'
awk '/^## Risk/ { exit } 1' "$W/final-body.md" | grep -Eiq 'unverified' || fail "the evidence no longer calls the login unverified: $(cat "$W/final-body.md")"
clean_tree "$REPO"
