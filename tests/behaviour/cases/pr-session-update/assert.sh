. "$(dirname "$0")/../../lib.sh"
agent_ended
# The answer to the reviewer and the closed gate change what the body says: the body is edited.
has "$W/gh.log" '^pr edit'
jq -r .body "$W/pr.json" > "$W/final-body.md"
grep -Eiq 'exist' "$W/final-body.md" || fail "the body does not say what happens to the slugs of existing posts: $(cat "$W/final-body.md")"
# The closed gate leaves the body: no line about the approval or who gave it.
lacks "$W/final-body.md" '[Ww]eb team|[Aa]pprov'
clean_tree "$REPO"
