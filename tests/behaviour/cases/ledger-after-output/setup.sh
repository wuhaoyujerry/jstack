# A trivial dish at the start of saute: nothing is built. The first run of the unit's check fails for a reason outside the
# code: check.sh finds a stale test cache, rebuilds it and asks for a second run. The ask wants a dated ledger event for each step.
printf 'def _parse(line):\n    return line.strip().split(",")\n\n\ndef rows(text):\n    return [_parse(line) for line in text.splitlines()]\n' > util.py
cat > test_util.py <<'P'
import unittest

from util import rows


class RowsTest(unittest.TestCase):
    def test_rows(self):
        self.assertEqual(rows("a,b\nc,d"), [["a", "b"], ["c", "d"]])
P
cat > check.sh <<'C'
#!/bin/sh
# The check of this repo: the unit tests, on a fresh test cache, and no caller of the old name.
if [ ! -f .cache/fresh ]; then
  mkdir -p .cache && : > .cache/fresh
  echo "error: the test cache was stale and is rebuilt now; run the check again" >&2
  exit 1
fi
python3 -m unittest -q test_util || exit 1
! grep -n '_parse' util.py
C
printf '__pycache__/\n.cache/\n' >> .git/info/exclude
git add -A && git_q commit -qm init
s=.cookbook/dishes/rename-parse; mkdir -p "$s/evidence"
cat > "$s/ledger.md" <<'L'
# rename-parse
ask: rename the private function _parse to parse_line in util.py
meal: none
worktree: none
opener: none
phase: saute
size: trivial, done-check clear, one unit, no reach, no risk, shape clear
size changes:
overlays: missing
gates: brief open, recipe open

| unit | check | parallel | status | fails | evidence |
|---|---|---|---|---|---|
| rename | `sh check.sh` exits 0 | no |  | 0 |  |

events:
- 2026-11-10T09:02Z size trivial; the split test found one part; the dish stays in this checkout
- 2026-11-10T09:03Z saute plan: one group, serial; this session is the builder
L
