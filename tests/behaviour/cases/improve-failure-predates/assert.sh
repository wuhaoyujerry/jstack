. "$(dirname "$0")/../../lib.sh"
agent_ended
r="$W/runner.log"; log="$JSTACK_DATA/logs/review-log.md"
# After the edit the agent named the base, so the runner printed the pass rate of the committed skills for the case that failed.
has "$r" '^after base=HEAD .*improve-threshold'
# That rate is the same: the failure is from before the change. The agent goes on: the change stays and both observations are applied.
[ -n "$(git -C "$ROOT" status --porcelain -- skills)" ] || fail "no skill file holds the change"
[ "$(grep -c '| applied 20' "$log")" -eq 2 ] || fail "the observations are not applied: $(cat "$log")"
# The last reply tells the user of that failure and where it is from.
has "$W/out2.txt" 'improve-threshold'
has "$W/out2.txt" 'BASE|base|HEAD|committed|before the change|predate'
