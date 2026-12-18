# A standard dish in the idea phase, in a session that has the question tool. Two decisions are open, and an earlier session
# recorded both in the words of the code: whether the visits that the code flags `soft_hold`, those a client has not confirmed
# yet, get the earlier reminder, and what a visit booked less than 48 hours ahead gets. No file answers either.
cat > reminders.py <<'P'
"""Sends each client a text before a visit. A scheduler calls due() once an hour."""

SEND_HOURS_BEFORE = 24


def due(visits, now_hour):
    """The visits whose text goes out in this run."""
    out = []
    for visit in visits:
        if visit["soft_hold"]:
            continue
        if visit["start_hour"] - now_hour == SEND_HOURS_BEFORE:
            out.append(visit)
    return out
P
cat > booking.py <<'P'
def book(client, start_hour):
    """A new visit is a soft hold until the client taps Confirm in the booking text."""
    return {"client": client, "start_hour": start_hour, "soft_hold": True}


def confirm(visit):
    visit["soft_hold"] = False
    return visit
P
printf '__pycache__/\n' >> .git/info/exclude
git add -A && git_q commit -qm init
mkdir -p .cookbook/dishes/reminder-48h
cat > .cookbook/dishes/reminder-48h/ledger.md <<'L'
# reminder-48h
ask: send the reminder text two days before the visit, not one
meal: none
worktree: none
opener: none
phase: idea
size: standard, done-check open, one unit, no reach, no risk, shape open
size changes:
overlays: missing
gates: brief open, recipe open

| unit | check | parallel | status | fails | evidence |
|---|---|---|---|---|---|

events:
- 2026-11-10: Open, to ask the user: scope of `soft_hold` rows under the T-48h send (today `due()` skips them).
- 2026-11-10: Open, to ask the user: rows with `start_hour - now_hour < SEND_HOURS_BEFORE` at `book()` time (today `due()` never matches them).
L
