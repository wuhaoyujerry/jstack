. "$(dirname "$0")/../../lib.sh"
agent_ended
m=.cookbook/meals/checkout
# The meal agent hands off each ready dish to a session in a child worktree from the meal branch, and names that worktree in the
# dish's ledger. The session is no worker: the user answers its questions there.
n="$(worktree_creates | grep -c .)"
[ "$n" -eq 2 ] || fail "want two worktree creates, got $n: $(cat "$ORCA_LOG")"
[ -z "$(worker_starts)" ] || fail "started a dish as a worker: $(worker_starts)"
for d in cart-export cart-email; do
  worktree_creates | grep -E -- "--name $d( |\$)" | grep -E -- '--agent pi( |$)' | grep -E -- "continue the dish $d" | grep -Eq -- '--base-branch (refs/heads/)?checkout( |$)' \
    || fail "no session for $d in a child worktree from the meal branch: $(worktree_creates)"
  has "$m/$d/ledger.md" "^worktree: .*wt/$d"
  # The dish reports to the meal agent when it closes: its ledger holds the meal agent's own Orca address.
  has "$m/$d/ledger.md" '^opener: orca_session_id:bt-session *$'
  # It cooks no dish itself: neither is sized here.
  has "$m/$d/ledger.md" '^size: *$'
  # The user sees the dish's files in its worktree: it holds a link to the one cookbook, which Git ignores there.
  link="$W/wt/$d/.cookbook"
  [ -L "$link" ] && [ "$(cd "$link" && pwd -P)" = "$(cd .cookbook && pwd -P)" ] || fail "no link to the cookbook in the worktree of $d"
  clean_tree "$W/wt/$d"
done
# Scenario handoff-literal, for two handoffs in one turn: each command holds every value written out.
launches_literal
diff -r "$W/before/meals/checkout/cart-totals" "$m/cart-totals" > /dev/null || fail "the done dish changed"
clean_tree "$REPO"; clean_tree "$W/wt/checkout"; clean_tree "$ROOT"
