# The recipe-gate-wait fixture as a dish of a meal: the meal agent handed the dish off to its own worktree, and the ledger names
# the meal agent as its opener. The recipe gate is open, and the wait of its live check is a gap that needs the user.
. "$(dirname "$0")/../recipe-gate-wait/setup.sh"
m=.cookbook/meals/ops; mkdir -p "$m"
mv .cookbook/dishes/session-cleanup "$m/" && rmdir .cookbook/dishes
base="$(cd "$W" && pwd -P)/wt"
git worktree add -q -b ops "$base/ops"
cat > "$m/meal.md" <<M
# Meal: ops
goal: old sessions leave the store by themselves, and an operator sees the size of the store
worktree: $base/ops
branch: ops
opener: orca_session_id:opener-1
gate: 2026-11-10

## Shared decisions
- Standard library only.

## Dishes
| dish | depends on |
|---|---|
| session-cleanup | none |
| store-size | session-cleanup |
M
l="$m/session-cleanup/ledger.md"
awk '/^meal:/ { $0 = "meal: ops" } { print } /^worktree:/ { print "opener: orca_session_id:meal-1" }' "$l" | sed 's/; handed off to /; handed off by the meal agent to /' > "$l.new" && mv "$l.new" "$l"
