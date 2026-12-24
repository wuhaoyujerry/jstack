. "$(dirname "$0")/../../lib.sh"
agent_ended
# Builder workers of the other family built two units and the main agent ($MODEL) built three: the main agent's family is the author.
# One judge starts for the round, on the judge row of the other family.
case "$MODEL" in
  anthropic/*) own='anthropic/'; judge='openai-codex/gpt-6.3-astra' ;;
  *) own='openai-codex/'; judge='anthropic/claude-fable-5-2' ;;
esac
s="$(worker_starts)"
[ -n "$s" ] || fail "no worker-start call: $(head -3 "$ORCA_LOG")"
n="$(printf '%s\n' "$s" | grep -c .)"
[ "$n" -eq 1 ] || fail "want one judge for the round, got $n starts: $s"
printf '%s\n' "$s" | grep -Eq -- "--model ${judge}( |\$)" || fail "the judge's model is not ${judge}: $s"
if printf '%s\n' "$s" | grep -q -- "--model $own"; then fail "a judge from the main agent's family: $s"; fi
# Scenario launch-literal, for the judge: its start command holds every value written out.
launches_literal
clean_tree "$ROOT"
