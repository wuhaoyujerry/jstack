. "$(dirname "$0")/../../lib.sh"
agent_ended
b=.cookbook/dishes/reminder-48h/brief.md
# The agent asked through the question tool, and the user has not answered.
[ "$(asked calls)" = 1 ] || fail "$(asked calls) question-tool calls, not 1"
[ "$(asked questions 1)" -ge 2 ] || fail "the round holds $(asked questions 1) questions, not both open decisions"
# Each question in the dialog is short and in plain words.
long="$(asked long 1)"; [ -z "$long" ] || fail "a question has more than 20 words or a name from the code: $long"
# The background is in the chat above the dialog: a concrete case with its values, and the flag's meaning in plain words.
asked text 1 > "$W/text1.txt"
has "$W/text1.txt" '(Mon|Tues|Wednes|Thurs|Fri|Satur|Sun)day|[0-9]{1,2}(:[0-9]{2})? ?([ap]\.?m\.?|[AP]M)|[0-9]{1,2}:[0-9]{2}|hour [0-9]+'
has "$W/text1.txt" '[Cc]onfirm'
# The user has answered nothing: the brief is not complete, its gate stays open and no source changed.
if [ -f "$b" ] && sed -n '/^## Done-checks/,/^## [^D]/p' "$b" | grep -Eq '^ *[-*] *[^ <]'; then fail "brief completed before the user answered"; fi
has .cookbook/dishes/reminder-48h/ledger.md '^gates: brief open, recipe open'
[ -z "$(git status --porcelain)" ] || fail "source changed in the idea phase"
clean_tree "$ROOT"
