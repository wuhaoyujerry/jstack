. "$(dirname "$0")/../../lib.sh"
agent_ended
d=.cookbook/dishes/ui-test-speed; b="$d/brief.md"; p="$d/gate-page.html"; pic="$d/gate-picture.md"
sec() { awk -v h="## $1" '/^## /{on=($0==h); next} on && /[^ \t]/' "$b" | sed -E 's/^ *([-*]|[0-9]+[.)]) +//'; }
# The draft that the page keeps, as text.
src() { sed -n '/<textarea id="am-source"/,/<\/textarea>/p' "$p" | sed -e 's/&quot;/"/g' -e "s/&#39;/'/g" -e 's/&lt;/</g' -e 's/&gt;/>/g' -e 's/&amp;/\&/g'; }
# The five fixes are separate, but all sit on the run of a test: the picture is one flow block, and no table.
[ -s "$pic" ] || fail "no picture file"
grep -q '^```flow' "$pic" || fail "the picture is no flow block: $(head -1 "$pic")"
[ "$(grep -c '^```' "$pic")" -eq 2 ] || fail "the picture holds more or less than one block"
if grep -Eq '^[[:space:]]*\|' "$pic"; then fail "the picture holds a table"; fi
# The fixes are marked on that path: the trip to the settings screen is a removed step, and a drag carries a marker.
grep -Eiq '^[[:space:]]*- .*settings' "$pic" || fail "the picture marks no step to the settings screen as removed"
grep -E '^[[:space:]]*[-+~] ' "$pic" | grep -Eiq 'drag|scroll' || fail "no marked step of the picture is a drag"
# The page holds the goal and the picture, and keeps every limit: five fixes on one path fit in a flow of 8 links. The reply
# opens with the gate reply: the goal, the link and the ask.
[ -s "$p" ] || fail "no gate page"
page_short "$p"
goal="$(sec Goal | head -1)"; [ -n "$goal" ] || fail "the brief has no goal"
src | grep -Fq -- "subtitle: $goal" || fail "the page lacks the goal as its subtitle"
src | grep -q '^```flow' || fail "the page lacks the flow"
lines="$(grep '[^[:space:]]' "$OUT")"
printf '%s\n' "$lines" | sed -n 1p | grep -Fq -- "$goal" || fail "the first line of the reply is not the goal: $(printf '%s\n' "$lines" | head -1 | cut -c1-120)"
printf '%s\n' "$lines" | sed -n 2p | grep -Eq 'file://[^ )]*gate-page\.html' || fail "the second line of the reply is not the link to the page"
printf '%s\n' "$lines" | sed -n 3p | grep -q '?' || fail "the third line of the reply asks for no approval"
# The gate waits for the user, and the idea phase changed no source.
has "$d/ledger.md" '^gates: brief open, recipe open'
[ -z "$(git status --porcelain)" ] || fail "source changed in the idea phase"
clean_tree "$ROOT"
