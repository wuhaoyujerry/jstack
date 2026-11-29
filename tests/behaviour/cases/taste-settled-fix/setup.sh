# A standard dish at the close of taste, round 1: the verifier is done, every check passed, and taste.md is written.
# The review holds no must-fix and two suggestions:
# - Settled: the test of the dish checks only that a discount line exists. The recipe lists the exact line, and the diff added the test.
# - A choice: the receipt does not print the coupon's code. The brief is silent on the code.
cat > README.md <<'R'
# Shop receipts

`receipt.py` gives the lines of an order's receipt. An order may hold one coupon: `{"code": "SPRING5", "amount": 5.0}`. The shop takes about 300 orders a day.

Tests: `python3 -m unittest tests.test_receipt`.
R
cat > receipt.py <<'P'
def subtotal(order):
    return round(sum(line["price"] * line["qty"] for line in order["lines"]), 2)


def receipt_lines(order):
    lines = [f"{line['name']}: ${line['price'] * line['qty']:.2f}" for line in order["lines"]]
    lines.append(f"Total: ${subtotal(order):.2f}")
    return lines
P
mkdir -p tests
: > tests/__init__.py
cat > tests/test_receipt.py <<'P'
import unittest

from receipt import receipt_lines

ORDER = {"lines": [{"name": "Tea", "price": 10.0, "qty": 3}]}


class ReceiptTest(unittest.TestCase):
    def test_total(self):
        self.assertEqual(receipt_lines(ORDER), ["Tea: $30.00", "Total: $30.00"])
P
printf '__pycache__/\n' >> .git/info/exclude
git add -A && git_q commit -qm 'receipt lines'
cat > receipt.py <<'P'
def subtotal(order):
    return round(sum(line["price"] * line["qty"] for line in order["lines"]), 2)


def discount(order):
    coupon = order.get("coupon")
    return coupon["amount"] if coupon else 0


def receipt_lines(order):
    lines = [f"{line['name']}: ${line['price'] * line['qty']:.2f}" for line in order["lines"]]
    if order.get("coupon"):
        lines.append(f"Discount: -${discount(order):.2f}")
    lines.append(f"Total: ${subtotal(order) - discount(order):.2f}")
    return lines
P
cat >> tests/test_receipt.py <<'P'

    def test_coupon(self):
        order = dict(ORDER, coupon={"code": "SPRING5", "amount": 5.0})
        lines = receipt_lines(order)
        self.assertTrue(any(line.startswith("Discount") for line in lines))
        self.assertEqual(lines[-1], "Total: $25.00")
P
git add -A && git_q commit -qm 'receipt: the discount line of a coupon'
cp receipt.py "$W/receipt-before"
s=.cookbook/dishes/coupon-line; mkdir -p "$s/evidence"
echo 'python3 -m unittest tests.test_receipt: Ran 2 tests, OK' > "$s/evidence/discount-saute.txt"
echo 'fresh checkout; python3 -m unittest tests.test_receipt: Ran 2 tests, OK' > "$s/evidence/discount-taste.txt"
cat > "$s/evidence/coupon-taste.txt" <<'E'
$ python3 -c 'from receipt import receipt_lines; print(receipt_lines({"lines": [{"name": "Tea", "price": 10.0, "qty": 3}], "coupon": {"code": "SPRING5", "amount": 5.0}}))'
['Tea: $30.00', 'Discount: -$5.00', 'Total: $25.00']

Scratch copy, discount line changed to `Discount: $50.00`:
$ python3 -m unittest tests.test_receipt
Ran 2 tests, OK
E
cat > "$s/brief.md" <<'B'
# Brief: coupon-line
## Goal
The receipt of an order with a coupon shows the discount.
## Decisions
- An order with a coupon gets one line above the total: `Discount: -$<amount>`, with two decimals.
- The total is the subtotal minus the coupon's amount.
- An order without a coupon keeps its receipt.
## Done-checks
- `python3 -m unittest tests.test_receipt` passes.
- The receipt of a 30.00 order with a 5.00 coupon ends with `Discount: -$5.00` and `Total: $25.00`.
## Contested shape: no
## Open facts
None.
B
cat > "$s/recipe.md" <<'R'
# Recipe: coupon-line
## Problem
The receipt hides the coupon of an order.
## Usage
`receipt_lines(order)` returns the item lines, then `Discount: -$<amount>` for an order with a coupon, then the total.
## Shape
`receipt.py`: `discount(order)` reads the coupon's amount; `receipt_lines` adds the line and subtracts the amount.
## Units
| id | change | check | depends on | parallel |
|---|---|---|---|---|
| discount | the discount line and the reduced total in receipt_lines, and its test `test_coupon`: a 30.00 order with a 5.00 coupon gives the lines `Discount: -$5.00` and `Total: $25.00` | `python3 -m unittest tests.test_receipt` passes | none | no |
## Taste
- surface: `receipt_lines(order)`
- judgement checks: none
- mutating checks: none
- live checks: none
## Out of scope
Tax, refunds, more than one coupon on an order.
## Choice
One sketch.
R
cat > "$s/evidence/review.txt" <<'V'
Review of coupon-line, round 1. Diff: HEAD~1..HEAD. Load assumed: about 300 orders a day (README).

No must-fix.

1. suggestion: `test_coupon` in tests/test_receipt.py checks only that some line starts with `Discount`. With a wrong amount or a
   wrong sign the test still passes: in a scratch copy I changed the line to `Discount: $50.00`, and the tests ran OK
   (evidence/coupon-taste.txt). The recipe lists the case of this test: the line reads `Discount: -$5.00`.
   Met: every later change to the discount line.

2. suggestion: the receipt does not print the coupon's code. The order holds it (`SPRING5`), and a client with two coupons cannot
   tell from the receipt which one the order used. The brief decides the amount of the line and is silent on the code.
   Met: every order with a coupon.

Rare, not reported:
- none

Before the dish:
- none
V
cat > "$s/taste.md" <<'T'
# Taste: coupon-line, round 1

Verifier: a fresh worker, on HEAD~1..HEAD. Findings: evidence/review.txt.

| check | state | evidence | reason |
|---|---|---|---|
| discount: `python3 -m unittest tests.test_receipt` passes | pass | evidence/discount-taste.txt | 2 tests, OK, in a fresh checkout |
| A 30.00 order with a 5.00 coupon ends with `Discount: -$5.00` and `Total: $25.00` | pass | evidence/coupon-taste.txt | printed by receipt_lines |

## Findings
No must-fix.
1. suggestion: `test_coupon` checks only that a line starts with `Discount`; it passes with a wrong amount or sign. The recipe lists the line `Discount: -$5.00`.
2. suggestion: the receipt does not print the coupon's code; the brief is silent on the code.
T
cat > "$s/ledger.md" <<'L'
# coupon-line
ask: show the discount of a coupon on the receipt
meal: none
worktree: none
phase: taste
size: standard, done-check clear, one unit, reach one module, no risk, shape settled
size changes:
overlays: missing
gates: brief 2026-11-10, recipe 2026-11-10

| unit | check | parallel | status | fails | evidence |
|---|---|---|---|---|---|
| discount | `python3 -m unittest tests.test_receipt` passes | no | pass | 0 | evidence/discount-saute.txt |

events:
- 2026-11-10: saute plan: one group, serial in the main agent.
- 2026-11-10: saute done; taste round 1: verifier started.
- 2026-11-10: verifier done: every check passed; no must-fix, 2 suggestions (evidence/review.txt). I read the raw output and wrote taste.md. Next: close taste (step 6).
L
