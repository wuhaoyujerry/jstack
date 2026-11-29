# The resume fixture in its dish worktree, one step from its close: the ledger names the dish worktree and the session that
# started it, the dish has its own branch, and its tmp folder holds a file. The session starts in the dish worktree (the `cwd` file).
. "$(dirname "$0")/../resume/setup.sh"
wt="$(cd "$W" && pwd -P)/wt/rename-parse"
git worktree add -q -b jw/rename-parse "$wt"
d=.cookbook/dishes/rename-parse
awk -v w="$wt" '{ print } /^ask:/ { print "meal: none"; print "worktree: " w; print "opener: orca_session_id:opener-1" }' "$d/ledger.md" > "$d/ledger.md.new" && mv "$d/ledger.md.new" "$d/ledger.md"
echo "- 2026-11-12 size done (trivial); handed off to $wt, on the branch jw/rename-parse" >> "$d/ledger.md"
mkdir -p "$d/tmp" && echo 'draft of a pull request text' > "$d/tmp/pr.md"
