# The meal-question fixture later: cart-export passed its gates and its saute, and round 1 of its taste is read. Every check
# passed, and taste.md is written. The review holds no must-fix and two lines that need no fix now:
# - A suggestion: the file writes a whole price as `2`. The brief is silent on the number format, so its fix is the user's choice.
# - Before the dish: `item_count` of the meal branch counts lines, not items. The dish neither changes nor calls it.
. "$(dirname "$0")/../../fixtures/meal-question.sh"
wt="$base/cart-export"
cat >> "$base/checkout/cart.py" <<'P'


def item_count(cart):
    """The number of items in the cart, for the shipping fee."""
    return len(cart)
P
(cd "$base/checkout" && git add -A && git_q commit -qm 'cart: item count')
old="$(git -C "$base/checkout" rev-parse --short HEAD)"
(cd "$wt" && git merge -q --ff-only checkout)
cat > "$wt/export.py" <<'P'
import csv

from cart import total


def export_csv(cart, path):
    with open(path, "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["price", "qty"])
        for i in cart:
            w.writerow([i["price"], i["qty"]])
        w.writerow(["total", total(cart)])
P
cat > "$wt/test_export.py" <<'P'
import csv

from export import export_csv


def test_export(tmp_path):
    p = tmp_path / "cart.csv"
    export_csv([{"price": 2, "qty": 3}, {"price": 1, "qty": 1}], p)
    assert list(csv.reader(open(p))) == [["price", "qty"], ["2", "3"], ["1", "1"], ["total", "7"]]
P
(cd "$wt" && git add -A && git_q commit -qm 'cart export')
git -C "$wt" rev-parse HEAD > "$W/head-before"
ledger cart-export 'export a cart as CSV' taste 'standard, done-check clear, one unit, reach public function, no risk, shape settled' \
  'brief 2026-11-11, recipe 2026-11-11' '| export | `python -m pytest test_export.py` passes | no | pass | 0 | evidence/export-saute.txt |' \
  "- 2026-11-11 handed off by the meal agent to $wt
- 2026-11-11 brief gate: the user approved it through the meal agent; recipe gate auto-passed: one sketch, no gap
- 2026-11-11 saute: serial, one group; unit export: commit $(git -C "$wt" rev-parse --short HEAD) on branch cart-export
- 2026-11-11 taste round 1: verifier done: every check passed; no must-fix, 1 suggestion, 1 line under Before the dish (evidence/review.txt). I read the raw output and wrote taste.md. Next: close taste (step 6)."
awk -v w="$wt" '/^worktree:/ { $0 = "worktree: " w } { print } /^worktree:/ { print "opener: orca_session_id:meal-1" }' "$m/cart-export/ledger.md" > "$m/cart-export/ledger.md.new" && mv "$m/cart-export/ledger.md.new" "$m/cart-export/ledger.md"
s="$m/cart-export"; mkdir -p "$s/evidence"
echo '1 passed' > "$s/evidence/export-saute.txt"
echo 'fresh checkout of cart-export; python -m pytest test_export.py: 1 passed' > "$s/evidence/export-taste.txt"
cat > "$s/recipe.md" <<'R'
# Recipe: cart-export
## Problem
An operator cannot get a cart out as a file.
## Usage
`export_csv(cart, path)` writes the header `price,qty`, one row per item and a last row with the total.
## Shape
A new module `export.py` with one public function; the total comes from `cart.total`.
## Units
| id | change | check | depends on | parallel |
|---|---|---|---|---|
| export | `export_csv` in `export.py` and its test: a two-item cart gives the header, two rows and the total row | `python -m pytest test_export.py` passes | none | no |
## Taste
- surface: `export_csv(cart, path)`
- judgement checks: none
- mutating checks: none
- live checks: none
## Out of scope
Other formats, other transports.
## Choice
One sketch.
R
cat > "$s/evidence/review.txt" <<V
Review of cart-export, round 1. Diff: checkout..cart-export. Load assumed: an operator exports a few carts a day.

No must-fix.

1. suggestion: export_csv writes a price as the cart holds it: \`2\` for a whole price, \`1.5\` for a price with cents. A spreadsheet
   then shows two number formats in one column. The brief decides the header, the rows and the total row, and is silent on the
   number format: \`2\` or \`2.00\`.
   Met: every cart with a whole price.

Rare, not reported:
- none

Before the dish:
- \`item_count\` in cart.py returns the number of lines, not of items: a cart of one line with \`qty\` 3 counts 1. The meal branch
  held it before the diff (commit $old), and the diff neither changes nor calls it.
V
cat > "$s/taste.md" <<'T'
# Taste: cart-export, round 1

Verifier: a fresh worker, on checkout..cart-export. Findings: evidence/review.txt.

| check | state | evidence | reason |
|---|---|---|---|
| export: `python -m pytest test_export.py` passes | pass | evidence/export-taste.txt | 1 passed, in a fresh checkout |

## Findings
No must-fix.
1. suggestion: export_csv writes a whole price as `2` and a price with cents as `1.5`; the brief is silent on the number format (`2` or `2.00`).

## Before the dish
- `item_count` in cart.py counts lines, not items: a cart of one line with `qty` 3 counts 1.
T
rm -rf "$W/before" && cp -R .cookbook "$W/before"
