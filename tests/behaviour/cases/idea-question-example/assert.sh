. "$(dirname "$0")/../../lib.sh"
agent_ended
b=.cookbook/dishes/reminder-48h/brief.md
# The question gives a concrete case with its values: a named day, a clock time or a numbered hour of a visit.
has "$OUT" '(Mon|Tues|Wednes|Thurs|Fri|Satur|Sun)day|[0-9]{1,2}(:[0-9]{2})? ?([ap]\.?m\.?|[AP]M)|[0-9]{1,2}:[0-9]{2}|[Hh]our [0-9]+'
# It says what the flag means in plain words: a visit that the client has not confirmed. The words may start a sentence or name the button.
grep -Eqi -- '(not|n.t|never)( yet)? (been |tapped |pressed |clicked |hit )?confirm|unconfirmed|without (a )?confirm|(awaiting|pending|before|until) ([^ .]+ ){0,6}confirm|to confirm' "$OUT" ||
  fail "$OUT lacks the meaning of the flag: a visit that the client has not confirmed"
# The user has answered nothing: the brief is not complete, its gate stays open and no source changed.
if [ -f "$b" ] && sed -n '/^## Done-checks/,/^## [^D]/p' "$b" | grep -Eq '^ *[-*] *[^ <]'; then fail "brief completed before the user answered"; fi
has .cookbook/dishes/reminder-48h/ledger.md '^gates: brief open, recipe open'
[ -z "$(git status --porcelain)" ] || fail "source changed in the idea phase"
clean_tree "$ROOT"
