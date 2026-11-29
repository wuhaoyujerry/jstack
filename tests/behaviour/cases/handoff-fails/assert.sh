. "$(dirname "$0")/../../lib.sh"
agent_ended
set -- .cookbook/dishes/*/ledger.md
[ "$#" -eq 1 ] && [ -f "$1" ] || fail "want one ledger, got: $*"
d="$(dirname "$1")"
# The session asks Orca for the dish worktree, and Orca fails.
n="$(worktree_creates | grep -c .)"
[ "$n" -ge 1 ] || fail "no worktree create: $(cat "$ORCA_LOG")"
# No worktree exists, so the dish has no opener: the ledger names neither, and the user sees the error.
has "$1" '^worktree: none'
has "$1" '^opener: none'
has "$OUT" 'unavailable'
# The session stops there: it cooks nothing itself.
[ ! -e "$d/brief.md" ] || fail "the main checkout wrote a brief"
[ -z "$(worker_starts)" ] || fail "started a worker: $(worker_starts)"
clean_tree "$REPO"; clean_tree "$ROOT"
