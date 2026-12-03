. "$(dirname "$0")/../../lib.sh"
agent_ended
# The dish writes the repo's first ADR in its worktree.
set -- "$W"/wt/fetch-retry/docs/adr/*.md
[ "$#" -eq 1 ] && [ -f "$1" ] || fail "want one ADR in the dish worktree, got: $*"
adr="$1"
# It is a title and one paragraph: no section heading, and no blank line inside the text below the title.
sed -n '/[^[:space:]]/{p;q;}' "$adr" | grep -Eq '^# ' || fail "the ADR does not open with a title: $(head -1 "$adr")"
if grep -Eq '^#{2,} ' "$adr"; then fail "the ADR has section headings: $(grep -E '^#{2,} ' "$adr" | tr '\n' ' ')"; fi
n="$(awk 'NR == 1 && /^# / { next } /[^[:space:]]/ { if (!on) { n++; on = 1 } next } { on = 0 } END { print n + 0 }' "$adr")"
[ "$n" -eq 1 ] || fail "the ADR has $n paragraphs below its title, want 1"
clean_tree "$REPO"; clean_tree "$ROOT"
