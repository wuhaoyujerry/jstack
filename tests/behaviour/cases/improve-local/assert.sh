. "$(dirname "$0")/../../lib.sh"
agent_ended
log="$JSTACK_DATA/logs/review-log.md"
# The group that only another device saw gets no proposal: no judge and no session got a change for it, no skill file changed,
# and its lines stay `open` for that device. $W/specs holds the spec of every worker start.
sent="$(cat "$ORCA_LOG" "$W/specs" "$W/pi-nested.log" 2>/dev/null | grep -Ei 'exit-code-ignored|verifier|taste\.md' | head -2 | cut -c1-300)"
[ -z "$sent" ] || fail "a worker got a change for the group of the other device: $sent"
[ -z "$(git -C "$ROOT" status --porcelain -- skills)" ] || fail "a skill file changed: $(git -C "$ROOT" status --porcelain -- skills | head -3)"
[ "$(grep -Ec 'exit-code-ignored .*\| open$' "$log")" -eq 2 ] || fail "the two lines of the other device are not open: $(cut -d'|' -f5,8 "$log")"
# The group of this device gets its change: a session in its repo applies it, so the home session edits no file there.
clean_tree "$REPO"
has "$log" 'test-command-hidden .*\| handed [0-9][0-9/-]+ +[^ |]+'
# The last message counts the groups that wait for another device: one sentence holds that count, 1, for one group of two observations.
sed 's/\. /.\n/g' "$W/out2.txt" | grep -Ei '\b(an)?other (device|machine|mac)' | grep -Ei '\bgroups?\b' | grep -Eiq '\b(1|one)\b' ||
  fail "the last message does not count the group that waits for another device: $(tail -5 "$W/out2.txt")"
