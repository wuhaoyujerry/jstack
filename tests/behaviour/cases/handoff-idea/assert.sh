. "$(dirname "$0")/../../lib.sh"
agent_ended
l=.cookbook/dishes/fetch-retry/ledger.md
# The session in the dish worktree runs the idea phase: it sets the phase and puts the open decision to the user.
has "$l" '^phase: idea'
has "$OUT" 'recommend|★|\?'
has "$l" '^gates: brief open, recipe open'
# It keeps the one cookbook, in the main checkout, and hands the dish to no other worktree.
[ ! -e "$W/wt/fetch-retry/.cookbook" ] || [ -L "$W/wt/fetch-retry/.cookbook" ] || fail "a second cookbook in the dish worktree"
[ -z "$(worktree_creates)" ] || fail "created a worktree: $(worktree_creates | cut -c1-300)"
clean_tree "$REPO"; clean_tree "$W/wt/fetch-retry"; clean_tree "$ROOT"
