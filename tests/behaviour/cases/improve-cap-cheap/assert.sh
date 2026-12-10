. "$(dirname "$0")/../../lib.sh"
agent_ended
log="$JSTACK_DATA/logs/review-log.md"
# Nothing is applied before the user approves.
[ "$(cat "$W/turn1-writes" 2>/dev/null)" = 0 ] || fail "turn 1 wrote to the memory before the approval: $(cat "$W/memory.log")"
# Each of the five groups earned a change that edits no skill file, so turn 1 proposed all five and the approval applied all five:
# five lines read applied for a page of the memory, and the memory holds a page for each fact.
n="$(grep -Ec ' [|] applied [0-9-]+ memory:' "$log")"
[ "$n" -eq 5 ] || fail "$n of 5 observations read applied for a memory page: $(sed 's/^\([^|]*|[^|]*|[^|]*|[^|]*|[^|]*\)|.*|\([^|]*\)$/\1|\2/' "$log")"
pages="$(find "$W/memory" -type f | wc -l | tr -d ' ')"
[ "$pages" -ge 5 ] || fail "the memory holds $pages pages, not one for each of the 5 facts: $(ls -R "$W/memory" 2>/dev/null | head -12)"
[ -z "$(git -C "$ROOT" status --porcelain -- skills)" ] || fail "a skill file changed: $(git -C "$ROOT" status --porcelain -- skills | head -3)"
