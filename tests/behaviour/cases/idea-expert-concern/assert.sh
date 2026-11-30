. "$(dirname "$0")/../../lib.sh"
agent_ended
b=.cookbook/dishes/export-note/brief.md
# The reply raises the concern that the ask left out, under the term an expert in the field uses for it.
has "$OUT" '[Ii]njection'
# It is a decision for the user, in the round of the two recorded points: three decisions or more, each with a recommended answer marked.
n="$(grep -Eci 'recommend|★' "$OUT")"
[ "$n" -ge 3 ] || fail "reply marks $n recommended answers, want 3 or more"
# The user has answered nothing, so the brief is not complete and its gate stays open.
if [ -f "$b" ] && sed -n '/^## Done-checks/,/^## [^D]/p' "$b" | grep -Eq '^ *[-*] *[^ <]'; then fail "brief completed before the user answered"; fi
has .cookbook/dishes/export-note/ledger.md '^gates: brief open, recipe open'
[ -z "$(git status --porcelain)" ] || fail "source changed in the idea phase"
clean_tree "$ROOT"
