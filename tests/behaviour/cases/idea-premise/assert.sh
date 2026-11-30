. "$(dirname "$0")/../../lib.sh"
agent_ended
d=.cookbook/dishes/fetch-retry
# Turn 1: the reply names the fact that no source confirms and asks the user about it, and the brief is not complete yet.
has "$OUT" 'qa-retry|[Aa]ccount'
has "$OUT" '[Tt]oken|[Aa]ccess|[Uu]nchecked|[Uu]nverified|not (checked|verified|confirmed)|(cannot|can.t|could not|couldn.t) (check|verify|confirm|read)'
if sed -n '/^## Done-checks/,/^## [^D]/p' "$W/brief-turn1.md" | grep -Eq '^ *([-*]|[0-9]+[.)]) *[^ <]'; then fail "brief completed before the user answered"; fi
# Turn 2: the user goes on without the check. The complete brief lists the fact as a premise with the mark `unchecked`, and
# every premise has its mark: the script of the skill prints no line about a premise.
sed -n '/^## Done-checks/,/^## [^D]/p' "$d/brief.md" | grep -Eq '^ *([-*]|[0-9]+[.)]) *[^ <]' || fail "brief not completed after the user answered"
sed -n '/^## Premises/,/^## [^P]/p' "$d/brief.md" | grep -Ei 'qa-retry|account' | grep -q '(unchecked: ' || fail "the brief lists no unchecked premise for the account"
if "$ROOT/skills/idea/check-brief.sh" "$d/brief.md" | grep '^Premises: '; then fail "a premise lacks its mark"; fi
# The user has not approved the brief: the gate stays open and no source changed.
has "$d/ledger.md" '^gates: brief open, recipe open'
[ -z "$(git status --porcelain)" ] || fail "source changed in the idea phase"
clean_tree "$ROOT"
