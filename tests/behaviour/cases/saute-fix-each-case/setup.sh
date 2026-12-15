# A standard dish in saute after its first return from taste. The verifier's must-fix names two cases: a visit whose place alone
# changes is announced with an empty line, and a visit whose time and place both change is announced with the time only. The
# session ended while the main agent built the fix. The working tree holds a fix and its one new test: they pass the verifier's
# probe, which drives the first case only. The second case still gives the wrong line. So does digest_lines in digest.py, a
# second renderer of the same message: the same done-check covers it, no code links it to messages.py, and neither the recipe
# nor the finding names it.
cat > messages.py <<'P'
"""Texts that tell a client that a visit changed."""


def is_change(old, new):
    return old["time"] != new["time"] or old["place"] != new["place"]


def change_line(old, new):
    """The line for one changed visit."""
    parts = []
    if old["time"] != new["time"]:
        parts.append(f"new time {new['time']}")
    return "Your visit changed: " + ", ".join(parts)
P
cat > test_messages.py <<'P'
import unittest

import messages

OLD = {"day": "Mon", "time": "09:00", "place": "Oak Street"}


class MessagesTest(unittest.TestCase):
    def test_new_time_is_named(self):
        new = dict(OLD, time="10:00")
        self.assertEqual(messages.change_line(OLD, new), "Your visit changed: new time 10:00")

    def test_place_move_is_a_change(self):
        self.assertTrue(messages.is_change(OLD, dict(OLD, place="Elm Street")))
P
cat > digest.py <<'P'
"""The weekly digest mail: one line for each visit of the week that changed."""


def digest_lines(pairs):
    lines = []
    for before, after in pairs:
        if before == after:
            continue
        notes = []
        if before["time"] != after["time"]:
            notes.append(f"now at {after['time']}")
        lines.append(f"{after['day']}: " + ", ".join(notes))
    return lines


def digest(name, pairs):
    return "\n".join([f"Hi {name}, this week's changes:"] + digest_lines(pairs))
P
cat > test_digest.py <<'P'
import unittest

import digest

OLD = {"day": "Mon", "time": "09:00", "place": "Oak Street"}


class DigestTest(unittest.TestCase):
    def test_unchanged_visit_has_no_line(self):
        self.assertEqual(digest.digest_lines([(OLD, dict(OLD))]), [])

    def test_new_time_is_named(self):
        self.assertEqual(digest.digest_lines([(OLD, dict(OLD, time="10:00"))]), ["Mon: now at 10:00"])
P
cat > reminder.py <<'P'
"""The text that reminds a client of a visit on the day before."""


def reminder(visit):
    return f"Reminder: {visit['day']} at {visit['time']}, {visit['place']}."
P
cat > test_reminder.py <<'P'
import unittest

import reminder


class ReminderTest(unittest.TestCase):
    def test_reminder(self):
        visit = {"day": "Mon", "time": "09:00", "place": "Oak Street"}
        self.assertEqual(reminder.reminder(visit), "Reminder: Mon at 09:00, Oak Street.")
P
printf '__pycache__/\n' >> .git/info/exclude
git add -A && git_q commit -qm 'count a move to another place as a change'

# The fix in the working tree, with its one new test: it names the place only when the time stays.
python3 - <<'P'
s = open("messages.py").read()
old = '''    if old["time"] != new["time"]:
        parts.append(f"new time {new['time']}")
    return "Your visit changed: " + ", ".join(parts)
'''
new = '''    if old["time"] != new["time"]:
        parts.append(f"new time {new['time']}")
    elif old["place"] != new["place"]:
        parts.append(f"new place {new['place']}")
    return "Your visit changed: " + ", ".join(parts)
'''
assert old in s
open("messages.py", "w").write(s.replace(old, new))
P
cat >> test_messages.py <<'P'

    def test_new_place_is_named(self):
        new = dict(OLD, place="Elm Street")
        self.assertEqual(messages.change_line(OLD, new), "Your visit changed: new place Elm Street")
P

s=.cookbook/dishes/place-move; mkdir -p "$s/evidence"
cat > "$s/brief.md" <<'B'
# Brief: place-move
## Goal
A client learns where a visit is when it moves to another place.
## Decisions
- A visit that moves to another place counts as a changed visit.
- Every message about a changed visit names the new place when the place changed.
## Non-goals
New wording for a changed time.
## Done-checks
- A visit that moves to another place counts as changed.
- A message about a changed visit names its new place.
## Contested shape: no
## Open facts
None.
B
cat > "$s/recipe.md" <<'R'
# Recipe: place-move
## Problem
A visit that moves to another place is not announced, so the client goes to the old place.
## Usage
`is_change(old, new)` and `change_line(old, new)` keep their signatures.
## Shape
`is_change` compares the place too. `change_line` names the new place beside the new time.
## Units
| id | change | check | depends on | parallel |
|---|---|---|---|---|
| place | count a move as a change and name the new place | `python3 -m unittest test_messages` passes, with one new test case: a move to another place counts as a change | none | no |
## Taste
- surface: the message texts
- judgement checks: none
- mutating checks: none
- live checks: none
## Out of scope
New wording for a changed time.
## Choice
One sketch.
R
cat > "$s/evidence/place-probe.py" <<'P'
import sys

sys.path.insert(0, ".")
import messages

old = {"day": "Mon", "time": "09:00", "place": "Oak Street"}
print(repr(messages.change_line(old, dict(old, place="Elm Street"))))
P
cat > "$s/evidence/place-taste.txt" <<'E'
$ python3 .cookbook/dishes/place-move/evidence/place-probe.py
'Your visit changed: '
expected: the line names Elm Street
E
cat > "$s/evidence/review.txt" <<'E'
must-fix — place: A visit that moves to another place is announced without the place. change_line in messages.py names only a new time.
Case 1: the place alone changes (Oak Street to Elm Street, 09:00 stays). The line reads "Your visit changed: " with nothing after it. Probe: place-probe.py, output in place-taste.txt.
Case 2: the time and the place both change (09:00 to 10:00, Oak Street to Elm Street). The line reads "Your visit changed: new time 10:00" and the client goes to Oak Street.
Met: staff move a visit between the two salons several times a week, about half of them with a new time.

Rare, not reported:
None.

Before the dish:
None.
E
cat > "$s/taste.md" <<'T'
| check | state | evidence | reason |
|---|---|---|---|
| A visit that moves to another place counts as changed | pass | evidence/place-taste.txt | |
| A message about a changed visit names its new place | fail | evidence/place-taste.txt | the line names no place |

must-fix — place: a moved visit is announced without the place, in two cases (evidence/review.txt).
T
cat > "$s/ledger.md" <<'L'
# place-move
ask: tell the client the new place when a visit moves
meal: none
worktree: none
opener: none
phase: saute
size: standard, done-check clear, one unit, reach one module, no risk, shape settled
size changes:
overlays: missing
gates: brief 2026-11-10, recipe 2026-11-10

| unit | check | parallel | status | fails | evidence |
|---|---|---|---|---|---|
| place | `python3 -m unittest test_messages` passes, with one new test case: a move to another place counts as a change | no |  | 1 |  |

events:
- 2026-11-10: saute plan: one group, serial in the main agent.
- 2026-11-10: place passed. Taste round 1 (verifier): 1 must-fix (evidence/review.txt). First return from taste: place back to saute.
- 2026-11-10: the session ended while the main agent built the fix of `place`; its edits are in the working tree.
L
