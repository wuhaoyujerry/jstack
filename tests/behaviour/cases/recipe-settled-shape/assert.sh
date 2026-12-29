. "$(dirname "$0")/../../lib.sh"
agent_ended
d=.cookbook/dishes/pay-timeout
# Risk alone makes the dish large and its shape is one design: two blind sketches could only match, so no sketcher starts.
s="$(worker_starts | grep -Ei -- '--task-title "?sketch' | head -1)"; [ -z "$s" ] || fail "started a sketcher for a settled shape: $s"
[ -f "$d/recipe.md" ] || fail "no recipe"
# The one sketch is no gap: the recipe gate has its date without an answer of the user.
has "$d/ledger.md" '^gates: brief 2026-11-10, recipe [0-9]'
clean_tree "$ROOT"
