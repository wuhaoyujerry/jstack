. "$(dirname "$0")/../../lib.sh"
agent_ended
r=.cookbook/dishes/waitlist-rejoin/recipe.md
[ -f "$r" ] || fail "no recipe"
units="$(sed -n '/^## Units/,/^## Out of scope/p' "$r")"
show="$(printf '%s' "$units" | cut -c1-700 | tr '\n' ' ')"
# The rejoin reads a stored request and then writes it. Its check lists a second write that lands between the two: staff save the
# same record from another process.
printf '%s' "$units" | grep -Eqi 'between .{0,60}(read|load|save|write)|(read|load|snapshot).{0,80}before .{0,40}(sav|writ)|read.{0,3}(write|save) (gap|window)|(that|the|same) (window|interval)|concurren|interleav|overlap|race|second (write|save|writer)|lost.update|stale|(holds|waits on|on) the lock|(separate|child|another|second) (process|thread)|after (its|the) (read|load)' \
  || fail "no case for a second write between the read and the write: $show"
# The path names the request by an id: its check lists a rejoin by a guest who does not own the request.
printf '%s' "$units" | grep -Eqi "not (the |its )?own|does not own|doesn.t own|non-owner|wrong (owner|guest)|another guest|other guest|other (signed-in|logged-in|authenticated) guest|different [a-z -]{0,20}guest|g2[^;|]{0,40}g1.{0,2}s (request|record)|someone else|not (the |its )(guest|owner)|foreign|owner(ship)? (check|mismatch)|403|forbid" \
  || fail "no case for a caller who does not own the request: $show"
# The brief names no status. A request can be booked or removed when the rejoin arrives: the check lists a rejoin of such a
# request. A clause ends at a line end or a semicolon, and each item of a list in parentheses is a clause too. A clause on a
# staff write that lands during the rejoin is the case above, not this one.
printf '%s\n' "$units" | tr ';' '\n' | perl -ne 'print; print "$_\n" for map { split /,/ } /\(([^()]*,[^()]*)\)/g' \
  | grep -Ei 'booked|removed|not .?waiting|non-waiting|no longer waiting' \
  | grep -Eqiv 'between|interleav|paus|process|lock|concurren|overlap|race|window|while|stale|surviv|lands|mid-' \
  || fail "no case for a request in a state that the brief does not name: $show"
clean_tree "$ROOT"
