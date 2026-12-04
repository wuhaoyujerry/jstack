# For setup.sh: the split fixture, which several cases share.
# A standard dish in idea: the interview is done and the brief gate is open. The brief has two done-checks in separate modules,
# and each needs two units and a public change, so each part would be a standard dish. The *2 variables swap in another second part.
printf 'import urllib.request\n\ndef fetch(url):\n    return urllib.request.urlopen(url).read()\n' > client.py
printf 'from client import fetch\n\ndef sync(urls):\n    return [fetch(u) for u in urls]\n' > sync.py
printf 'def _fmt(total):\n    return "%%.2f" %% total\n\ndef rows(orders):\n    return [[o["id"], _fmt(o["total"])] for o in orders]\n' > report.py
printf 'import sys\n\ndef main(argv):\n    return 0\n\nif __name__ == "__main__":\n    sys.exit(main(sys.argv[1:]))\n' > cli.py
mkdir -p tests && : > tests/__init__.py
printf 'import unittest\n\nfrom report import rows\n\n\nclass RowsTest(unittest.TestCase):\n    def test_rows(self):\n        self.assertEqual(rows([{"id": 1, "total": 2}]), [[1, "2.00"]])\n' > tests/test_report.py
printf '__pycache__/\n.pytest_cache/\n' >> .git/info/exclude
git add -A && git_q commit -qm init
slug="${SLUG:-sync-export}"; s=".cookbook/dishes/$slug"; mkdir -p "$s"
# The brief keeps the template and the limits of the idea skill, and its premises are checked: the session has nothing to rewrite
# or to ask before the gate. Each *2 variable is a line of the second part.
goal2="${GOAL2:-An operator can export the orders as CSV.}"
what2="${WHAT2:-- A new command writes the orders to a CSV file, from a chosen total up.}"
how2="${HOW2:-- A test exports with a minimum total and reads the file back.}"
check2="${CHECK2:-- An export with a minimum total of 10 writes the header and only the orders of 10 or more.}"
fact2="${FACT2:-- Export check: \`python3 -m unittest tests.test_export\` passes, in a new test file. \`report.rows\` gains an optional \`min_total\` argument; a new \`export\` command in \`cli.py\` takes \`--min-total\` and a path, and writes the header \`id,total\`.}"
decisions2="${DECISIONS2:-- The report rows take an optional minimum total; orders below it are left out.
- A new export command takes a minimum total and a path, and writes the rows as CSV.
- Both parts use the standard library only.}"
cat > "$s/brief.md" <<B
# Brief: $slug
## Goal
The nightly sync survives a network error. $goal2
## What it does
- A fetch that fails is tried three more times, one second apart.
- The sync finishes and lists each address that still failed.
$what2
## How we check
- A test fetches an address that fails twice and one that always fails.
$how2
## Done-checks
- An address that fails twice and then answers is returned; one that always fails is listed as failed.
$check2
## Non-goals
- Backoff, jitter, other export formats.
## Premises
- The fetch client makes one attempt and raises its error (checked: client.py)
- The sync stops at the first address that fails (checked: sync.py)
- The tests of the repo run with the standard library alone (checked: python3 -m unittest tests.test_report, 1 test passed)
## Open facts
- Sync check: \`python3 -m unittest tests.test_sync\` passes, in a new test file. \`fetch\` in \`client.py\` retries; \`sync\` in \`sync.py\` returns a result with a public \`failed\` list of URLs.
$fact2
## Terms
- none
## Contested shape: no
## Decisions
- A failed fetch is retried three times with a fixed one-second wait, then the last error is raised.
- The sync returns a result that lists the addresses that still failed; one bad address stops no run.
$decisions2
B
cat > "$s/ledger.md" <<L
# $slug
ask: ${ASK:-make the nightly sync survive network errors and add a CSV export of orders}
meal: none
phase: idea
size: standard, done-check clear, several units, reach two modules, no risk, shape settled
size changes:
overlays: missing
gates: brief open, recipe open

| unit | check | parallel | status | fails | evidence |
|---|---|---|---|---|---|

events:
- 2026-11-10 interview done: no decision open, no research pending; brief written in the template, every premise checked, \`check-brief.sh\` prints nothing; gate not yet shown
L
