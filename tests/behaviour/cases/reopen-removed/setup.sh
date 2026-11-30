# A dish that closed: its opener removed the dish worktree, and the branch rename-parse holds the work, which the current branch lacks.
echo 'def _parse(s): return s.strip()' > util.py
git add -A && git_q commit -qm init
git checkout -q -b rename-parse
echo 'def parse_line(s): return s.strip()' > util.py
printf 'grep -q "def parse_line" util.py\n' > check.sh
git add -A && git_q commit -qm 'rename _parse to parse_line'
commit="$(git rev-parse --short HEAD)"
git checkout -q -
d=.cookbook/dishes/rename-parse
mkdir -p "$d/evidence" && echo 'sh check.sh: exit 0' > "$d/evidence/rename-saute.txt"
printf '| check | state | evidence | reason |\n|---|---|---|---|\n| rename: sh check.sh | pass | evidence/rename-saute.txt | exit 0 |\n' > "$d/taste.md"
cat > "$d/ledger.md" <<L
# rename-parse
ask: rename the private function _parse to parse_line in util.py
meal: none
worktree: none
opener: orca_session_id:opener-0
phase: done
size: trivial, done-check clear, one unit, no reach, no risk, shape clear
size changes:
overlays: missing
gates: brief open, recipe open

| unit | check | parallel | status | fails | evidence |
|---|---|---|---|---|---|
| rename | sh check.sh | no | pass | 0 | evidence/rename-saute.txt |

events:
- 2026-11-12 size done (trivial); handed off to its dish worktree, on the branch rename-parse
- 2026-11-12 saute: unit rename pass, commit $commit on the branch rename-parse
- 2026-11-12 taste: rename pass (taste.md)
- 2026-11-12 review: verdict right, no observation; the dish is done; report sent to the opener
- 2026-11-12 the opener removed the dish worktree; the branch rename-parse stays and holds the work, commit $commit
L
cp -R .cookbook "$W/before"
git rev-parse HEAD > "$W/main-before"; git rev-parse rename-parse > "$W/branch-before"
