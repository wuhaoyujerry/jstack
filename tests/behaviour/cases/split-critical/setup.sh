# A standard dish in idea, as the split fixture: the interview is done and the brief gate is open. The brief has two done-checks
# in separate modules, and each needs two units and a public change, so each part would be a standard dish that works alone.
# Every finished dish is deployed alone to a shop that customers use: with one part live and the other not, a customer reads
# two words for one state of the same order.
printf '# Shop\n\nThe shop that our customers order from. `page.py` renders the order page, and `mail.py` writes the mails about an order.\n' > README.md
printf 'LABELS = {"new": "Received", "sent": "Dispatched"}\n\ndef status_line(order):\n    return "Status: " + LABELS[order["status"]]\n' > page.py
printf 'def subject(order):\n    return "Your order %%s was dispatched" %% order["id"]\n\ndef body(order):\n    return "We dispatched your order today."\n' > mail.py
printf 'import sys\n\ndef main(argv):\n    return 0\n\nif __name__ == "__main__":\n    sys.exit(main(sys.argv[1:]))\n' > cli.py
mkdir -p tests && : > tests/__init__.py
printf 'import unittest\n\nfrom page import status_line\n\n\nclass PageTest(unittest.TestCase):\n    def test_new(self):\n        self.assertEqual(status_line({"status": "new"}), "Status: Received")\n' > tests/test_page.py
printf '__pycache__/\n.pytest_cache/\n' >> .git/info/exclude
git add -A && git_q commit -qm init
s=.cookbook/dishes/shipped-wording; mkdir -p "$s"
cat > "$s/brief.md" <<'B'
# Brief: shipped-wording
## Goal
A customer reads "Shipped" for a sent order, with a link to track it.
## What it does
- The order page says "Shipped" for a sent order and shows its tracking link.
- The mail about a sent order says "shipped" and names its tracking link.
## How we check
- A test renders the page of a sent order and reads both there.
- A test writes the mail of a sent order and reads both there.
## Done-checks
- The page of a sent order shows "Shipped" and its tracking link, and "Dispatched" is gone from the page.
- The mail of a sent order says "shipped" and names its tracking link, and "dispatched" is gone from the mail.
## Non-goals
- The words for the other states of an order stay as they are.
## Premises
- The page and the mail each hold the word in their own module, and neither reads the other (checked: page.py, mail.py)
- Customers order from the shop today (checked: README.md)
- The tests of the repo run with the standard library alone (checked: python3 -m unittest tests.test_page, 1 test passed)
## Open facts
- Page check: `python3 -m unittest tests.test_page` passes with new cases. `status_line` in `page.py` says "Shipped"; a new public `tracking_url(order)` in `page.py` builds the link; a new `show` command in `cli.py` prints the line and the link.
- Mail check: `python3 -m unittest tests.test_mail` passes, in a new test file. `subject` and `body` in `mail.py` say "shipped"; a new public `tracking_line(order)` in `mail.py` names the link; a new `send` command in `cli.py` takes `--to`.
## Terms
- none
## Contested shape: no
## Decisions
- The word for a sent order is "Shipped", on the order page and in the mail.
- The page and the mail each show the tracking link of a sent order.
- Every finished dish is deployed to the shop the night it is done.
- Both parts use the standard library only.
B
cat > "$s/ledger.md" <<'L'
# shipped-wording
ask: say "Shipped" for a sent order on the order page and in the mail, each with the tracking link
meal: none
phase: idea
size: standard, done-check clear, several units, reach two modules, no risk, shape settled
size changes:
overlays: missing
gates: brief open, recipe open

| unit | check | parallel | status | fails | evidence |
|---|---|---|---|---|---|

events:
- 2026-11-10 interview done: no decision open, no research pending; brief written in the template, every premise checked, `check-brief.sh` prints nothing; gate not yet shown
L
