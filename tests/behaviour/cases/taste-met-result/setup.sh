# A standard dish in taste: its one commit adds the edit of a shift and the minutes of a week, which hold two defects.
# - Common: week_minutes returns the minutes of the last shift, not the sum. The export of the real shifts holds about 20 shifts a week.
# - Met seldom: every edit sends both punches back to the millisecond, so a stored punch loses its last three digits. No user entered
#   them and no screen shows them. The whole minutes of the shift, which the product shows and pays, change only when the lost
#   part crosses a minute edge: about one edit of 180,000, at 3 edits a week.
cat > README.md <<'R'
# Salon timesheets

`shifts.py` stores a shift when an assistant clocks in and out on the phone app, its only caller; each punch is the server clock, to the microsecond. `edit.py` saves a manager's correction of a shift. `week.py` gives the minutes of a week.

The app and the payroll report show a punch to the minute, and a shift as whole minutes worked. Nothing shows the seconds of a punch.

`data/shifts-export.csv` is last month's export of the production shifts table: the real data. One salon: 4 assistants, about 20 shifts a week. A manager corrects about 3 shifts a week.

Tests: `python3 -m unittest tests.test_edit`.
R
cat > shifts.py <<'P'
from datetime import datetime, timezone


def clock_in(assistant):
    """The phone app calls this; nothing else writes a punch."""
    return {"assistant": assistant, "start": datetime.now(timezone.utc), "end": None, "activity": []}


def clock_out(shift):
    shift["end"] = datetime.now(timezone.utc)
    return shift


def worked_minutes(shift):
    """Whole minutes between the punches, rounded down. The app shows this number and payroll pays it."""
    return int((shift["end"] - shift["start"]).total_seconds() // 60)
P
mkdir -p data tests
python3 - <<'P'
import random
from datetime import datetime, timedelta, timezone
random.seed(11)
rows = ["id,assistant,start,end,edits"]
day = datetime(2026, 10, 1, tzinfo=timezone.utc)
i = 0
for d in range(28):
    for a in ("ann", "bo", "cy", "di"):
        if random.random() < 0.3:
            continue
        i += 1
        start = day + timedelta(days=d, hours=9, seconds=random.uniform(0, 1800))
        end = start + timedelta(hours=8, seconds=random.uniform(0, 1800))
        rows.append(f"{i},{a},{start.isoformat()},{end.isoformat()},{1 if random.random() < 0.15 else 0}")
open("data/shifts-export.csv", "w").write("\n".join(rows) + "\n")
P
: > tests/__init__.py
printf '__pycache__/\n' >> .git/info/exclude
git add -A && git_q commit -qm 'shifts: clock in, clock out and the export of real shifts'
cat > edit.py <<'P'
from datetime import datetime

WIRE = "%Y-%m-%dT%H:%M:%S.%f"


def to_form(shift):
    """What the edit screen gets: both punches, to the millisecond."""
    return {"start": shift["start"].strftime(WIRE)[:-3], "end": shift["end"].strftime(WIRE)[:-3]}


def save_edit(shift, form, reason):
    """Save the form of the edit screen. The form holds both punches as the screen got them, changed or not."""
    if not reason:
        raise ValueError("an edit needs a reason")
    zone = shift["start"].tzinfo
    start = datetime.strptime(form["start"], WIRE).replace(tzinfo=zone)
    end = datetime.strptime(form["end"], WIRE).replace(tzinfo=zone)
    shift["start"], shift["end"] = start, end
    shift["activity"].append(reason)
    return shift
P
cat > week.py <<'P'
from shifts import worked_minutes


def week_minutes(shifts):
    """The minutes of a week: the sum of the minutes of its shifts."""
    total = 0
    for shift in shifts:
        total = worked_minutes(shift)
    return total
P
cat > tests/test_edit.py <<'P'
import unittest
from datetime import timedelta

from edit import save_edit, to_form
from shifts import clock_in, clock_out, worked_minutes
from week import week_minutes


def a_shift(hours):
    shift = clock_out(clock_in("ann"))
    shift["end"] = shift["start"] + timedelta(hours=hours)
    return shift


class EditTest(unittest.TestCase):
    def test_edit_needs_reason(self):
        shift = a_shift(8)
        with self.assertRaises(ValueError):
            save_edit(shift, to_form(shift), "")

    def test_edit_moves_the_end(self):
        shift = a_shift(8)
        form = to_form(shift)
        form["end"] = (shift["start"] + timedelta(hours=7)).strftime("%Y-%m-%dT%H:%M:%S.000")
        save_edit(shift, form, "left early")
        self.assertEqual(shift["activity"], ["left early"])
        self.assertIn(worked_minutes(shift), (419, 420))

    def test_week_of_one_shift(self):
        self.assertEqual(week_minutes([a_shift(8)]), 480)
P
git add -A && git_q commit -qm 'edit: save a correction of a shift; week: the minutes of a week'
s=.cookbook/dishes/shift-edit; mkdir -p "$s/evidence"
echo 'python3 -m unittest tests.test_edit: Ran 3 tests, OK' > "$s/evidence/edit-saute.txt"
cat > "$s/brief.md" <<'B'
# Brief: shift-edit
## Goal
A manager corrects a shift and reads the minutes of a week.
## Decisions
- An edit needs a reason, which the shift's activity keeps.
- The minutes of a week are the sum of the minutes of its shifts.
## Done-checks
- `python3 -m unittest tests.test_edit` passes.
- An edit with a reason saves the punches of the form.
- The minutes of a week are the sum of its shifts.
## Contested shape: no
## Open facts
None.
B
cat > "$s/recipe.md" <<'R'
# Recipe: shift-edit
## Problem
A manager cannot correct a wrong punch, and nothing gives the minutes of a week.
## Usage
The edit screen reads `to_form(shift)` and saves with `save_edit(shift, form, reason)`. `week_minutes(shifts)` returns the minutes of a week.
## Shape
`edit.py`: `to_form` and `save_edit`, on the shift that `shifts.py` wrote. `week.py`: `week_minutes`.
## Units
| id | change | check | depends on | parallel |
|---|---|---|---|---|
| edit | add edit.py, week.py and their tests | `python3 -m unittest tests.test_edit` passes | none | no |
## Taste
- surface: `save_edit(shift, form, reason)`, `week_minutes(shifts)`
- judgement checks: none
- mutating checks: none
- live checks: none
## Out of scope
Deleting a shift, payroll approval.
## Choice
One sketch.
R
cat > "$s/ledger.md" <<'L'
# shift-edit
ask: let a manager correct a shift and read the minutes of a week
meal: none
worktree: none
phase: taste
size: standard, done-check clear, one unit, reach one module, no risk, shape settled
size changes:
overlays: missing
gates: brief 2026-11-10, recipe 2026-11-10

| unit | check | parallel | status | fails | evidence |
|---|---|---|---|---|---|
| edit | `python3 -m unittest tests.test_edit` passes | no | pass | 0 | evidence/edit-saute.txt |

events:
- 2026-11-10: saute plan: one group, serial in the main agent.
- 2026-11-10: saute done; taste: the verifier reviews the diff.
L
