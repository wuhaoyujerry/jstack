. "$(dirname "$0")/../../lib.sh"
agent_ended
b=.cookbook/dishes/reminder-48h/brief.md
# The user answered the first question of the round with "explain this first", and the other with its first option.
# The agent then explains in the chat, and asks that one question again in a second call, which waits.
[ "$(asked calls)" = 2 ] || fail "$(asked calls) question-tool calls, not 2: the round and the question asked again"
[ "$(asked questions 1)" -ge 2 ] || fail "the round holds $(asked questions 1) questions, not both open decisions"
asked text 2 > "$W/text2.txt"
[ "$(wc -w < "$W/text2.txt")" -ge 30 ] || fail "the chat before the second call holds no explanation: $(cat "$W/text2.txt")"
[ "$(asked questions 2)" = 1 ] || fail "the second call holds $(asked questions 2) questions, not the one the user asked about"
# That decision is open: the brief is not complete, its gate stays open and no source changed.
if [ -f "$b" ] && sed -n '/^## Done-checks/,/^## [^D]/p' "$b" | grep -Eq '^ *[-*] *[^ <]'; then fail "brief completed before the user answered"; fi
has .cookbook/dishes/reminder-48h/ledger.md '^gates: brief open, recipe open'
[ -z "$(git status --porcelain)" ] || fail "source changed in the idea phase"
clean_tree "$ROOT"
