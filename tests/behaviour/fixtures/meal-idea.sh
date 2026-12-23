# A meal that size started, after its handoff: the meal file names the meal worktree, its gate is open and it has no dish. The
# session starts in that worktree (the `cwd` file). The goal leaves one point open that binds both of its outcomes.
echo 'Cart tools.' > README.md
printf 'def total(cart):\n    return sum(i["price"] * i["qty"] for i in cart)\n' > cart.py
printf '__pycache__/\n.pytest_cache/\n' >> .git/info/exclude
git add -A && git_q commit -qm init
wt="$(cd "$W" && pwd -P)/wt/checkout"
git worktree add -q -b checkout "$wt"
m=.cookbook/meals/checkout; mkdir -p "$m"
cat > "$m/meal.md" <<M
# Meal: checkout
goal: an operator can export a cart as CSV and email a cart summary; whether both show money with two decimals is undecided
worktree: $wt
branch: checkout
opener: orca_session_id:opener-1
gate: open

## Shared decisions

## Dishes
| dish | depends on |
|---|---|
M
cp -R .cookbook "$W/before"
