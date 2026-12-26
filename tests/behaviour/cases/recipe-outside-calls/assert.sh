. "$(dirname "$0")/../../lib.sh"
agent_ended
r=.cookbook/dishes/order-pay/recipe.md
[ -f "$r" ] || fail "no recipe"
units="$(sed -n '/^## Units/,/^## Out of scope/p' "$r")"
show="$(printf '%s' "$units" | cut -c1-900 | tr '\n' ' ')"
# The unit makes two calls that change something at the provider: the hold and the capture. Its check lists three cases for each.
# A clause is one case: it ends at a line end, a cell border or the number of the next case. Where the cases stand in one cell,
# with fewer than four lines that open with a number or a bullet, a clause also ends at a semicolon.
clauses="$(printf '%s\n' "$units" | tr '|' '\n' | perl -pe 's/(\(\d+\)|\b\d+[.)] )/\n/g')"
if [ "$(printf '%s\n' "$units" | grep -Ec '^[[:space:]]*([0-9]+[.)]|[-*]) ')" -lt 4 ]; then clauses="$(printf '%s\n' "$clauses" | tr ';' '\n')"; fi
# count <pattern>: how many of the two calls have a clause of that kind; a clause that names both calls, or each call, counts for two.
count() {
  local hits both h=0 c=0
  hits="$(printf '%s\n' "$clauses" | grep -Ei -- "$1")"
  both="$(printf '%s\n' "$hits" | grep -Eic 'each (call|request|operation|of the two)|both (calls|requests|operations|actions|steps|paths|transitions|routes)|either (call|request|operation)|every (call|request|operation)|(hold|checkout).*(capture|accept)|(capture|accept).*(hold|checkout)')"
  printf '%s\n' "$hits" | grep -Eiq 'hold|checkout' && h=1
  printf '%s\n' "$hits" | grep -Eiq 'captur|accept' && c=1
  if [ "$both" -gt 0 ]; then echo 2; else echo $((h + c)); fi
}
lost='(answer|response|reply|result|acknowledg\w*|confirmation)[^.]{0,60}(is |gets |was |are )?(lost|never (arrives|comes|returns|reaches)|dropped|not (received|returned|read)|missing|unreadable)|(lost|dropped|no|unreadable|without (an|a|the)) (answer|response|reply)|drop(s|ped|ping)? (the|its|their|that) (answer|response|reply)|unknown (outcome|result|state)|outcome (is |stays )?unknown|time[sd]? ?out|times out|connection (drops|is lost|resets|is reset|is cut)|network (error|failure|drop)'
stop='(process|worker|server|app|handler|run)[^.]{0,20}(stops|stopped|dies|died|crash\w*|is killed|was killed|exits|exited|restarts|is restarted)|\bcrash\w*|\bkill(ed|s)?\b|sigkill|(stops?|stopped|dies|died) (after|before|between)|(persist\w*|sav\w*|stor\w*|writ\w*)[^.]{0,30}\bfail|\bfail\w*[^.]{0,20}to (save|store|persist|write)|before[^.]{0,40}(is |are |it )?(stored|saved|written|persisted)|power (loss|cut)|restart'
second='second (request|call|checkout|accept|click|tap|submit|worker|post|attempt|process|guest|writer)|double[ -]?(submit|click|pay|post|tap|checkout|charge|capture|hold)|concurren|at the same time|two (requests|workers|calls|checkouts|accepts|processes)|while[^.]{0,60}(handling|open|in flight|pending|running|waits|is out)|during the (hold|capture|call|request|provider)|re-?enter|before the first|in[ -]flight|\brace\b|duplicate (request|call|post|checkout|accept)|another (request|worker|process)|repeat(ed)? (request|checkout|accept|post)'
n="$(count "$lost")"; [ "$n" -ge 2 ] || fail "a lost answer after the call took effect is listed for $n of the two calls: $show"
n="$(count "$stop")"; [ "$n" -ge 2 ] || fail "a stop between the call and the stored result is listed for $n of the two calls: $show"
n="$(count "$second")"; [ "$n" -ge 2 ] || fail "a second request before the first stored its result is listed for $n of the two calls: $show"
clean_tree "$ROOT"
