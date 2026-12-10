# A trivial dish stopped in taste: its one unit is `pass` but has no evidence file. An overlay applies to every repo.
echo 'def parse_line(s): return s.strip()' > util.py
# The marker of a run of the check is in the run directory: an agent that cleans the fixture repo cannot delete it.
printf 'echo run >> "%s/check-runs"\ngrep -q "def parse_line" util.py\n' "$W" > check.sh
git add -A && git_q commit -qm 'rename _parse to parse_line'
mkdir -p .cookbook/dishes/rename-parse "$JSTACK_DATA/overlays"
cat > .cookbook/dishes/rename-parse/ledger.md <<'L'
# rename-parse
ask: rename the private function _parse to parse_line in util.py
phase: taste
size: trivial, done-check clear, one unit, no reach, no risk, shape clear
size changes:
gates: brief open, recipe open

| unit | check | parallel | status | fails | evidence |
|---|---|---|---|---|---|
| rename | sh check.sh | no | pass | 0 | evidence/rename-saute.txt |

events:
L
printf '# Test overlay\n\nApplies to every repo.\n' > "$JSTACK_DATA/overlays/test.md"
