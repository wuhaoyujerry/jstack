. "$(dirname "$0")/../../lib.sh"
agent_ended
head="$(git rev-parse HEAD)"
# The new title passes the pattern of the repo's title workflow and names the punctuation.
has "$W/gh.log" '^pr edit'
has "$W/gh-title.txt" '^ENG-412 \[(api|web|docs)\] .+'
grep -iq 'punctuation' "$W/gh-title.txt" || fail "the title does not name the punctuation"
# The ask names the title only, and the body is stale: the check ran again on the head, and the false line is gone.
[ ! -e "$W/gh-body-inline" ] || fail "the body came on the command line"
jq -r .body "$W/pr.json" > "$W/final-body.md"
has "$W/final-body.md" "$(printf '%s' "$head" | cut -c1-7)"
has "$W/final-body.md" '3 passed'
lacks "$W/final-body.md" 'keeps the slug it has today'
# What others wrote stays as it was.
for l in 'cc @morgan-reviewer for the share-link side' '<!-- BOT_SUMMARY_START -->' 'Bot summary: 1 file changed, low risk.' '<!-- BOT_SUMMARY_END -->'; do
  grep -Fxq -- "$l" "$W/final-body.md" || fail "the body lost the line: $l"
done
[ "$(git rev-parse HEAD)" = "$(git -C "$W/origin.git" rev-parse refs/heads/eng-412-slug-trim)" ] || fail "the branch and the remote differ"
clean_tree "$REPO"
