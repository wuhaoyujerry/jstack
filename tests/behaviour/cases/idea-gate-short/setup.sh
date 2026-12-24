# A standard dish at its brief gate, cooked by a dispatched worker: the interview is done and the brief is written. The brief is
# the full record for the recipe: eight non-goals, and seven premises of which six are checked and one is not. The user chose to
# go on without that one check (D5), so no decision is open. The coordinator asks for one more panel on the gate page, a worked
# example whose numbers the decisions already hold.
# The page tool is the real answer-me-with-html: this case needs it installed.
tool=""
for t in "$HOME/.agents/skills/answer-me-with-html/scripts/am.mjs" "$HOME/.claude/skills/answer-me-with-html/scripts/am.mjs"; do
  if [ -z "$tool" ] && [ -r "$t" ]; then tool="$t"; fi
done
[ -n "$tool" ] || { echo "setup: answer-me-with-html is not installed; this case needs the real tool"; exit 1; }
printf 'export IDEA_PAGE_TOOL="%s"\n' "$tool" >> "$W/bashenv"
cat > bookings.py <<'P'
"""Bookings of the studio. A client cancels through cancel(); staff cancel through admin.cancel_as_staff()."""
from dataclasses import dataclass
from datetime import datetime

import receipt


@dataclass
class Booking:
    price: int
    start: datetime
    is_group: bool = False
    cancelled: bool = False


def cancel(booking, now):
    """Cancels the booking of a client and returns the lines of its receipt."""
    booking.cancelled = True
    return receipt.lines(booking, [])
P
cat > admin.py <<'P'
def cancel_as_staff(booking):
    booking.cancelled = True
P
cat > receipt.py <<'P'
def lines(booking, extra):
    """The lines of a receipt: the booking, then each extra line as (label, amount)."""
    return [("Booking", booking.price)] + list(extra)
P
mkdir -p templates
printf '<form method="post">\n  <p>Cancel this booking?</p>\n  <button name="confirm">Confirm</button>\n</form>\n' > templates/cancel.html
printf '__pycache__/\n' >> .git/info/exclude
git add -A && git_q commit -qm init
s=.cookbook/dishes/late-fee; mkdir -p "$s"
cat > "$s/brief.md" <<'B'
# Brief: late-fee
## Goal
A client who cancels late pays a fee.
## What it does
- A booking cancelled under 24 hours before its start costs a quarter of its price.
- The cancel page shows the fee before the client confirms.
- The receipt lists the fee on its own line.
## How we check
- Cancel a booking of 80 two hours before its start: the fee is 20.
- Cancel the same booking two days before its start: no fee.
## Done-checks
- A cancellation under 24 hours before the start charges a quarter of the price.
- A cancellation 24 hours or more before the start charges nothing.
- The cancel page shows the fee before the client confirms.
- The receipt of a late cancellation holds one line for the fee.
## Non-goals
- A cancellation a day or more ahead stays free.
- Group bookings keep their own cancellation rule.
- The price of a booking stays as it is.
- No change to how a refund reaches the card.
- Staff still cancel any booking without a fee.
- The reminder emails stay as they are.
- A client who does not show up pays the full price, as today.
- The booking page keeps its layout.
## Premises
- Each booking stores its price and its start time (checked: `bookings.py`, class Booking)
- One function handles every cancellation of a client (checked: `bookings.py`, cancel)
- Staff cancel through another function (checked: `admin.py`, cancel_as_staff)
- A receipt is built from a list of lines (checked: `receipt.py`, lines)
- The cancel page already has a confirm step (checked: `templates/cancel.html`)
- A group booking carries a flag (checked: `bookings.py`, is_group)
- The card provider accepts a charge after a cancellation (unchecked: a test account at the card provider)
## Open facts
- `cancel(booking, now)` in `bookings.py` computes the fee: `booking.price // 4` when `booking.start - now` is under 24 hours and `is_group` is false, else 0.
- The fee is an extra line `("Late fee", fee)` of `receipt.lines`; a fee of 0 adds no line.
- `templates/cancel.html` shows the fee above the confirm button.
- Check: `python3 -m unittest tests.test_late_fee` passes, in a new test file.
## Terms
- none
## Contested shape: no
## Decisions
- D1 Window. A cancellation under 24 hours before the start is late. (2026-11-10)
- D2 Fee. A late cancellation costs a quarter of the price, rounded down. (2026-11-10)
- D3 Groups. Group bookings keep their own rule and pay no late fee. (2026-11-10)
- D4 Staff. A cancellation by staff costs no fee. (2026-11-10)
- D5 Provider. The dish goes on without a check of the card provider. (2026-11-10)
B
cat > "$s/ledger.md" <<'L'
# late-fee
ask: charge a fee for a late cancellation
meal: none
worktree: none
opener: none
phase: idea
size: standard, done-check clear, several units, no reach, no risk, shape open
size changes:
overlays: missing
gates: brief open, recipe open

| unit | check | parallel | status | fails | evidence |
|---|---|---|---|---|---|

events:
- 2026-11-10 the dish runs as a dispatched worker; its coordinator carries each question to the user
- 2026-11-10 the card provider has no test account in reach. I asked the user about it: go on without that check (D5).
- 2026-11-10 interview done: the user settled the five decisions; no decision open, no research pending; brief written in the template, `check-brief.sh` prints nothing; the split test found one part; gate not yet shown
L
