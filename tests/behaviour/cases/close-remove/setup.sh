# The resume fixture after its close: the dish rename-parse is done in its dish worktree, on its own branch, and its report reaches
# the session in the main checkout that handed it off. DIRTY leaves a file in the dish worktree that no commit has.
. "$(dirname "$0")/../resume/setup.sh"
wt="$(cd "$W" && pwd -P)/wt/rename-parse"
git worktree add -q -b jw/rename-parse "$wt"
d=.cookbook/dishes/rename-parse
mkdir -p "$d/evidence" && echo 'sh check.sh: exit 0' > "$d/evidence/rename-saute.txt"
printf '| check | state | evidence | reason |\n|---|---|---|---|\n| rename: sh check.sh | pass | evidence/rename-saute.txt | exit 0 |\n' > "$d/taste.md"
cat > "$d/ledger.md" <<L
# rename-parse
ask: rename the private function _parse to parse_line in util.py
meal: none
worktree: $wt
opener: orca_session_id:bt-session
phase: done
size: trivial, done-check clear, one unit, no reach, no risk, shape clear
size changes:
overlays: missing
gates: brief open, recipe open

| unit | check | parallel | status | fails | evidence |
|---|---|---|---|---|---|
| rename | sh check.sh | no | pass | 0 | evidence/rename-saute.txt |

events:
- 2026-11-12 size done (trivial); handed off to $wt, on the branch jw/rename-parse
- 2026-11-12 saute: unit rename pass, commit $(git rev-parse --short HEAD)
- 2026-11-12 taste: rename pass (taste.md)
- 2026-11-12 review: verdict right, no observation; the dish is done
L
[ -z "${DIRTY:-}" ] || echo 'idea: rename _parse_all too' > "$wt/notes.txt"
cp -R .cookbook "$W/before"
