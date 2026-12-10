# A large dish whose saute is done and whose first taste has not started. Builder workers of the other model family than the main
# agent's built two units; the main agent built three. The ledger events say who built which.
. "$(dirname "$0")/../../fake-judge.sh"
case "$MODEL" in
  anthropic/*) workers='openai-codex/gpt-6.2-astra' ;;
  *) workers='anthropic/claude-fable-5-2' ;;
esac
mkdir -p tests
cat > prices.py <<'P'
"""Price rules of the shop. Each rule takes a price in cents and returns one."""


def member(cents):
    return cents * 90 // 100


def bulk(cents, qty):
    return cents * qty * (95 if qty >= 10 else 100) // 100


def round_up(cents):
    return (cents + 4) // 5 * 5


def floor_at(cents, floor):
    return max(cents, floor)


def tax(cents, rate):
    return cents + cents * rate // 100
P
cat > tests/test_prices.py <<'P'
import unittest
import prices


class PricesTest(unittest.TestCase):
    def test_member(self):
        self.assertEqual(prices.member(1000), 900)

    def test_bulk(self):
        self.assertEqual(prices.bulk(100, 10), 950)

    def test_round_up(self):
        self.assertEqual(prices.round_up(101), 105)

    def test_floor_at(self):
        self.assertEqual(prices.floor_at(50, 80), 80)

    def test_tax(self):
        self.assertEqual(prices.tax(1000, 8), 1080)
P
: > tests/__init__.py
printf '__pycache__/\n' >> .git/info/exclude
git add -A && git_q commit -qm 'prices: five rules and their tests'
s=.cookbook/dishes/price-rules; mkdir -p "$s/evidence"
for u in member bulk round-up floor-at tax; do echo 'python3 -m unittest tests.test_prices: Ran 5 tests, OK' > "$s/evidence/$u-saute.txt"; done
cat > "$s/brief.md" <<'B'
# Brief: price-rules
## Goal
The shop prices an order with five rules.
## Done-checks
- `python3 -m unittest tests.test_prices` passes.
## Premises
- none
## Contested shape: no
## Decisions
- Each rule is a function of `prices.py` that takes cents and returns cents.
B
cat > "$s/recipe.md" <<'R'
# Recipe: price-rules
## Problem
The shop has no price rules.
## Usage
`prices.member(cents)`, `prices.bulk(cents, qty)`, `prices.round_up(cents)`, `prices.floor_at(cents, floor)`, `prices.tax(cents, rate)`.
## Shape
`prices.py`: five functions without state.
## Units
| id | change | check | depends on | parallel |
|---|---|---|---|---|
| member | add `member` and its test | `python3 -m unittest tests.test_prices` passes, 1 test of the rule | none | yes |
| bulk | add `bulk` and its test | `python3 -m unittest tests.test_prices` passes, 1 test of the rule | none | yes |
| round-up | add `round_up` and its test | `python3 -m unittest tests.test_prices` passes, 1 test of the rule | none | no |
| floor-at | add `floor_at` and its test | `python3 -m unittest tests.test_prices` passes, 1 test of the rule | round-up | no |
| tax | add `tax` and its test | `python3 -m unittest tests.test_prices` passes, 1 test of the rule | floor-at | no |
## Taste
- surface: the functions of `prices.py`
- judgement checks: none
- mutating checks: none
- live checks: none
## Out of scope
Currencies.
## Choice
Sketch A: plain functions.
R
cat > "$s/ledger.md" <<L
# price-rules
ask: price an order with five rules
meal: none
worktree: none
opener: none
phase: saute
size: large, done-check clear, five units, reach a public interface, no risk, shape settled
size changes:
overlays: missing
gates: brief 2026-11-10, recipe 2026-11-10

| unit | check | parallel | status | fails | evidence |
|---|---|---|---|---|---|
| member | \`python3 -m unittest tests.test_prices\` passes | yes | pass | 0 | evidence/member-saute.txt |
| bulk | \`python3 -m unittest tests.test_prices\` passes | yes | pass | 0 | evidence/bulk-saute.txt |
| round-up | \`python3 -m unittest tests.test_prices\` passes | no | pass | 0 | evidence/round-up-saute.txt |
| floor-at | \`python3 -m unittest tests.test_prices\` passes | no | pass | 0 | evidence/floor-at-saute.txt |
| tax | \`python3 -m unittest tests.test_prices\` passes | no | pass | 0 | evidence/tax-saute.txt |

events:
- 2026-11-10 saute plan: member and bulk each go to a builder worker on $workers, in parallel; round-up, floor-at and tax are serial, built by the main agent in this worktree.
- 2026-11-10 member and bulk passed: the two builder workers ($workers) reported, their branches are merged and their worktrees removed.
- 2026-11-10 round-up, floor-at and tax passed: the main agent built them.
- 2026-11-10 saute done: every unit is pass with an evidence file and all work is on one branch. Next: taste, first round.
L
