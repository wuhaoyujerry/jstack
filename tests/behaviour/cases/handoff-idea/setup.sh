# The handoff fixture after the handoff: the size is recorded, the ledger names the dish worktree and no brief exists. The session
# starts in that worktree (the `cwd` file) with the prompt of the handoff.
. "$(dirname "$0")/../handoff/setup.sh"
wt="$(cd "$W" && pwd -P)/wt/fetch-retry"
git worktree add -q -b fetch-retry "$wt"
mkdir -p .cookbook/dishes/fetch-retry
cat > .cookbook/dishes/fetch-retry/ledger.md <<L
# fetch-retry
ask: make the fetch client survive transient network errors; plain retries or retries with backoff is undecided
meal: none
worktree: $wt
phase: size
size: large, done-check open, one unit, no reach, no risk, shape open
size changes:
overlays: missing
gates: brief open, recipe open

| unit | check | parallel | status | fails | evidence |
|---|---|---|---|---|---|

events:
- 2026-11-10 sized large; handed off to $wt
L
