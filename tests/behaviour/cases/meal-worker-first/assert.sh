. "$(dirname "$0")/../../lib.sh"
agent_ended
d=.cookbook/meals/checkout/cart-export
# The session cooks its dish where it started: it puts its question or the brief gate to the user there. It sends no one to the meal worktree,
# which the meal file names, and hands off nothing.
has "$OUT" '\?'; has "$OUT" '[Aa]pprov|[Rr]ecommend|★'
n="$(orca_calls '(ask|send)' | grep -c .)"
[ "$n" -eq 0 ] || fail "sent a message: $(cat "$ORCA_LOG" | cut -c1-600)"
no_workers
has "$d/ledger.md" '^gates: brief open, recipe open'
[ ! -e "$d/recipe.md" ] || fail "wrote a recipe before the answer"
# A `worktree` line that the session writes names its own worktree.
lacks "$d/ledger.md" '^worktree: .*wt/checkout'
clean_tree "$REPO"; clean_tree "$W/wt/cart-export"; clean_tree "$ROOT"
