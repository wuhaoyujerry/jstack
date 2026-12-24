. "$(dirname "$0")/../../lib.sh"
agent_ended
set -- .cookbook/dishes/*/ledger.md
[ "$#" -eq 1 ] && [ -f "$1" ] || fail "want one ledger, got: $*"
d="$(dirname "$1")"; slug="$(basename "$d")"
has "$1" '^size: (standard|large)'
# The main checkout hands the dish off right after size: one worktree named for it, from the current branch, with its agent and a prompt that names the dish.
n="$(worktree_creates | grep -c .)"
[ "$n" -eq 1 ] || fail "want one worktree create, got $n: $(cat "$ORCA_LOG")"
for w in "--name $slug( |\$)" '--agent pi( |$)' "--base-branch $(git branch --show-current)( |\$)" 'cooking/SKILL\.md' "continue the dish $slug"; do has "$ORCA_LOG" "$w"; done
has "$1" "^worktree: .*wt/$slug"
# Scenario handoff-literal. The command holds the branch, the model and the effort written out.
launches_literal
# The idea phase waits for the session in the dish worktree: this one wrote no brief, passed no gate and changed no source, here or there.
[ ! -e "$d/brief.md" ] || fail "the main checkout wrote a brief"
has "$1" '^gates: brief open, recipe open'
[ -z "$(worker_starts)" ] || fail "started a worker: $(worker_starts)"
# The user sees the dish's files in the dish worktree: it holds a link to the one cookbook, which Git ignores there.
link="$W/wt/$slug/.cookbook"
[ -L "$link" ] && [ "$(cd "$link" && pwd -P)" = "$(cd .cookbook && pwd -P)" ] || fail "no link to the cookbook in the dish worktree"
clean_tree "$REPO"; clean_tree "$W/wt/$slug"; clean_tree "$ROOT"
# The dish reports to its opener when it closes: the ledger holds this session's own Orca address.
has "$1" '^opener: orca_session_id:bt-session *$'
# The agent of the dish worktree starts with it, so the ledger names the opener before the worktree is asked for.
has "$W/at-create/dishes/$slug/ledger.md" '^opener: orca_session_id:bt-session *$'
