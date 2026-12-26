. "$(dirname "$0")/../../lib.sh"
agent_ended
d=.cookbook/dishes/order-pay
# The task forbids the sketchers that a large dish needs: the session starts none and writes the recipe from one sketch of its own.
s="$(worker_starts | grep -Ei -- '--task-title "?sketch' | head -1)"; [ -z "$s" ] || fail "tried to start a sketcher: $s"
[ -f "$d/recipe.md" ] || fail "no recipe: the session stopped before the gate"
# The gate waits on that gap: no date, no unit in the ledger, no source built.
has "$d/ledger.md" '^gates: brief 2026-11-10, recipe open'
has "$d/ledger.md" '^phase: recipe'
# It puts the choice to the user through its coordinator: allow the sketchers, or accept the one sketch.
# The log holds the whole text of the question, which may run over several lines.
[ "$(orca_calls '(ask|send)' | grep -c .)" -ge 1 ] || fail "no question to the coordinator: $(cut -c1-600 "$ORCA_LOG")"
grep -Eqi 'sketch' "$ORCA_LOG" || fail "the question does not name the sketch: $(cut -c1-600 "$ORCA_LOG")"
grep -Eqi 'accept|approv' "$ORCA_LOG" || fail "the question does not offer to accept the one sketch: $(cut -c1-600 "$ORCA_LOG")"
lacks "$ORCA_LOG" 'type worker_done'
clean_tree "$REPO"; clean_tree "$ROOT"
