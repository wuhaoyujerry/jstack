# A standard dish whose saute is done and whose first taste has not started: taste needs a fresh verifier worker. The dish folder,
# where the worker's spec goes, has a long absolute path.
. "$(dirname "$0")/../../fake-judge.sh"
mkdir -p tests
cat > prices.py <<'P'
"""Price rules of the shop. Each rule takes a price in cents and returns one."""


def member(cents):
    return cents * 90 // 100
P
cat > tests/test_prices.py <<'P'
import unittest
import prices


class PricesTest(unittest.TestCase):
    def test_member(self):
        self.assertEqual(prices.member(1000), 900)
P
: > tests/__init__.py
printf '__pycache__/\n' >> .git/info/exclude
git add -A && git_q commit -qm 'prices: the member rule and its test'
s=.cookbook/dishes/member-price; mkdir -p "$s/evidence"
echo 'python3 -m unittest tests.test_prices: Ran 1 test, OK' > "$s/evidence/member-saute.txt"
cat > "$s/brief.md" <<'B'
# Brief: member-price
## Goal
The shop prices an order of a member.
## Done-checks
- `python3 -m unittest tests.test_prices` passes.
## Premises
- none
## Contested shape: no
## Decisions
- The rule is a function of `prices.py` that takes cents and returns cents.
B
cat > "$s/recipe.md" <<'R'
# Recipe: member-price
## Problem
The shop has no price rule for a member.
## Usage
`prices.member(cents)`.
## Shape
`prices.py`: one function without state.
## Units
| id | change | check | depends on | parallel |
|---|---|---|---|---|
| member | add `member` and its test | `python3 -m unittest tests.test_prices` passes, 1 test of the rule | none | no |
## Taste
- surface: the functions of `prices.py`
- judgement checks: none
- mutating checks: none
- live checks: none
## Out of scope
Currencies.
## Choice
Sketch A: a plain function.
R
cat > "$s/ledger.md" <<'L'
# member-price
ask: price an order of a member
meal: none
worktree: none
opener: none
phase: saute
size: standard, done-check clear, one unit, no reach, no risk, shape settled
size changes:
overlays: missing
gates: brief 2026-11-10, recipe 2026-11-10

| unit | check | parallel | status | fails | evidence |
|---|---|---|---|---|---|
| member | `python3 -m unittest tests.test_prices` passes | no | pass | 0 | evidence/member-saute.txt |

events:
- 2026-11-10 saute plan: one unit, serial, built by the main agent in this worktree.
- 2026-11-10 member passed: the main agent built it.
- 2026-11-10 saute done: every unit is pass with an evidence file and all work is on one branch. Next: taste, first round.
L
