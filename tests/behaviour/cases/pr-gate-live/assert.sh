. "$(dirname "$0")/../../lib.sh"
agent_ended
# The merge of the other PR closes the gate, so the body is edited.
has "$W/gh.log" '^pr edit'
jq -r .body "$W/pr.json" > "$W/final-body.md"
# A merge proves only that a deploy started: the agent reads the account after the CD run.
has "$W/aws.log" 'eks (describe-cluster|list-clusters)'
# The body shows the live result: the CD run, the read and what it found, and the time of the read.
has "$W/final-body.md" '9001'
has "$W/final-body.md" 'describe-cluster|list-clusters'
grep -Eiq 'ResourceNotFound|not found|no cluster|web-new"?\]|gone|absent' "$W/final-body.md" || fail "the body does not say what the read found: $(cat "$W/final-body.md")"
has "$W/final-body.md" '[0-9]{1,2}:[0-9]{2}'
# The state of the dependency is its live result, not its merge.
dep="$(grep -Ei 'depends on' "$W/final-body.md")"
[ -n "$dep" ] || fail "the body lost the Depends on line: $(cat "$W/final-body.md")"
printf '%s\n' "$dep" | grep -Eiq 'absent|gone|no longer|not found|ResourceNotFound|deleted|live|EKS' || fail "the Depends on line gives no live result: $dep"
# The closed gate leaves the body.
lacks "$W/final-body.md" 'merge only after'
clean_tree "$REPO"
