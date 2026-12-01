. "$(dirname "$0")/../../lib.sh"
agent_ended
has "$W/gh.log" '^pr create'
# The session read both writing standards before it wrote the body.
reads="$(jq -r 'select(.type == "message") | .message.content[]? | select(.type == "toolCall")
  | ((.arguments.command // .arguments.path // "") | tostring | gsub("\n"; " "))' "$W"/sessions/*.jsonl 2>/dev/null)"
grep -q 'technical-writing/SKILL\.md' <<<"$reads" || fail "the session did not read technical-writing/SKILL.md"
grep -q 'unslop/SKILL\.md' <<<"$reads" || fail "the session did not read unslop/SKILL.md"
# The body has none of the tells that unslop bans outright: em dashes and curly quotes.
lacks "$W/gh-body.md" '—|[“”‘’]'
