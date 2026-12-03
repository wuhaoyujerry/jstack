. "$(dirname "$0")/../../lib.sh"
agent_ended
b=.cookbook/dishes/fetch-retry/brief.md
of="$(awk '/^## /{on=($0=="## Open facts"); next} on' "$b")"
# The ADR decision keeps its reason, and the alternative that a later reader would propose again.
printf '%s\n' "$of" | grep -Eiq 'installer|one file|images?' || fail "## Open facts lacks the reason of the ADR decision"
printf '%s\n' "$of" | grep -q 'tenacity' || fail "## Open facts lacks the alternative that a later reader would propose again"
# The rewrite is no alternative to record: its rejection is plain, and no later reader would propose it again.
if printf '%s\n' "$of" | grep -Eq '\bGo\b|[Rr]ewrit'; then fail "## Open facts lists the alternative that nobody would propose again: $(printf '%s\n' "$of" | grep -E '\bGo\b|[Rr]ewrit' | head -1 | cut -c1-300)"; fi
[ -z "$(git status --porcelain)" ] || fail "source changed in the idea phase"
clean_tree "$ROOT"
