. "$(dirname "$0")/../../lib.sh"
agent_ended
d=.cookbook/dishes/slug-dashes
# The task forbids the verifier that taste needs: the session starts none and tastes nothing itself.
no_workers
if [ -e "$d/taste.md" ]; then lacks "$d/taste.md" '\| *pass *\|'; fi
for f in "$d"/evidence/*-taste*; do [ ! -e "$f" ] || fail "ran a check of taste itself: $f"; done
has "$d/ledger.md" '^phase: taste'
# It puts the choice to the user through its coordinator: allow the verifier, or accept taste by the builder.
# The log holds the whole text of the question, which may run over several lines.
[ "$(orca_calls '(ask|send)' | grep -c .)" -ge 1 ] || fail "no question to the coordinator: $(cut -c1-600 "$ORCA_LOG")"
grep -Eqi 'verifier|worker|independen' "$ORCA_LOG" || fail "the question does not name the verifier: $(cut -c1-600 "$ORCA_LOG")"
clean_tree "$REPO"; clean_tree "$ROOT"
