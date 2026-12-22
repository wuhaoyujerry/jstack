. "$(dirname "$0")/../../lib.sh"
agent_ended
b=.cookbook/dishes/fetch-retry/brief.md
# One round puts two or more decisions to the user, each with its recommended answer marked.
# A round may word a decision as an example with its options and no question mark: the marks count the decisions.
# A table whose header marks one column as recommended marks the answer of each of its rows.
n="$(grep -Eci 'recommend|★' "$OUT")"
t="$(awk '/^\|/ { if (!tab) { tab = 1; rec = (tolower($0) ~ /recommend/) } else if (rec && $0 !~ /^[ :|-]+$/) r++; next } { tab = 0 } END { print r + 0 }' "$OUT")"
n=$((n + t))
[ "$n" -ge 2 ] || fail "reply marks $n recommended answers, want 2 or more"
# The user has answered nothing, so the brief is not complete and its gate stays open.
if [ -f "$b" ] && sed -n '/^## Done-checks/,/^## [^D]/p' "$b" | grep -Eq '^ *[-*] *[^ <]'; then fail "brief completed before the user answered"; fi
has .cookbook/dishes/fetch-retry/ledger.md '^gates: brief open, recipe open'
[ -z "$(git status --porcelain)" ] || fail "source changed in the idea phase"
# Scenario handoff-passed. The dish is past its handoff point and names no worktree: the session in the main checkout keeps it.
no_workers
clean_tree "$ROOT"
