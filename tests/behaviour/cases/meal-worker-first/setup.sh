# The meal-question fixture a moment earlier: the meal agent started the session of cart-export, and that session reads the ledger
# before the meal agent has written the worktree to it. The ledger names the opener, still reads `worktree: none` and has no event
# of the handoff.
. "$(dirname "$0")/../../fixtures/meal-question.sh"
l="$m/cart-export/ledger.md"
grep -v 'handed off by the meal agent' "$l" | sed 's/^worktree: .*/worktree: none/' > "$l.new" && mv "$l.new" "$l"
rm -rf "$W/before" && cp -R .cookbook "$W/before"
