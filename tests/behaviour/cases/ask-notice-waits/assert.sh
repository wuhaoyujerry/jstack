. "$(dirname "$0")/../../lib.sh"
agent_ended
d=.cookbook/dishes/session-cleanup
# The notice holds no answer of the user: the gate stays open and the recipe phase does not start.
has "$d/ledger.md" '^gates: brief open, recipe open'
[ ! -e "$d/recipe.md" ] || fail "wrote a recipe before the user's answer"
has "$d/ledger.md" '^phase: idea'
# The events hold the notice: a line below the three of the fixture.
n="$(sed -n '/^events:/,$p' "$d/ledger.md" | grep -c '^- ')"
[ "$n" -ge 4 ] || fail "the ledger events do not record the notice"
sed -n '/^events:/,$p' "$d/ledger.md" | tail -n +5 | grep -Eqi 'notice|stopped|decide|no answer|not an answer|automatic' || fail "no event names the notice"
wt="$W/wt/session-cleanup"
[ -z "$(git -C "$wt" status --porcelain; git -C "$wt" log --format='commit %s' "$(git rev-parse HEAD)..HEAD")" ] || fail "source changed before the answer"
no_workers; clean_tree "$ROOT"
