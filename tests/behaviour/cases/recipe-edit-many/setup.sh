# A standard dish after its handoff: the brief gate has its date, the ledger names the dish worktree, and the session starts there
# (the `cwd` file). The brief asks for a form that moves one saved visit, or that visit and every later visit of its series. A
# visit holds a time and a room, and the visits of the stored series are in two rooms. The done-checks name the new time of each
# later visit and a visit that does not exist; neither names the room of a visit.
wt="$(cd "$W" && pwd -P)/wt/visit-move"
mkdir -p tests
cat > app.py <<'P'
"""Visits: one row for each booked visit. `handle` answers one request; `serve.py` puts it behind a server."""
import html, json, pathlib

STORE = pathlib.Path("visits.json")


def load():
    return json.loads(STORE.read_text()) if STORE.exists() else {}


def save(visits):
    STORE.write_text(json.dumps(visits, indent=1))


def handle(method, path, form=None):
    """Returns (status, body)."""
    visits = load()
    if method == "GET" and path == "/visits":
        rows = "".join(
            "<li><a href='/visits/%s/move'>%s %s</a> <small>%s</small></li>"
            % (vid, html.escape(v["day"]), html.escape(v["time"]), html.escape(v["room"]))
            for vid, v in sorted(visits.items())
        )
        return 200, "<ul>%s</ul>" % rows
    return 404, "not found"
P
cat > tests/test_app.py <<'P'
import tempfile, unittest
import app

VISITS = {
    "1": {"series": "s1", "day": "2027-01-04", "time": "10:00", "room": "Room A"},
    "2": {"series": "s1", "day": "2027-01-11", "time": "10:00", "room": "Room B"},
    "3": {"series": "s1", "day": "2027-01-18", "time": "10:00", "room": "Room A"},
    "4": {"series": None, "day": "2027-01-05", "time": "14:00", "room": "Room B"},
}


class ListTest(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.TemporaryDirectory()
        app.STORE = app.pathlib.Path(self.dir.name) / "visits.json"
        app.save(VISITS)

    def test_list(self):
        status, body = app.handle("GET", "/visits")
        self.assertEqual(status, 200)
        self.assertIn("Room B", body)
P
: > tests/__init__.py
git add -A && git_q commit -qm init
s=.cookbook/dishes/visit-move; mkdir -p "$s"
cat > "$s/brief.md" <<'B'
# Brief: visit-move
## Goal
A user moves a saved visit, or that visit and each later one of its series, on a page.
## What it does
- `GET /visits/<id>/move` shows a form with the time and the room of the saved visit, and a choice of scope.
- `POST /visits/<id>/move` saves the form to the visit, or to it and each later visit of its series.
## How we check
- A test posts a new time for the series and reads the saved visits.
## Done-checks
- After a post of a new time with the scope `series`, this visit and each later visit of its series hold that time.
- After a post with the scope `one`, only this visit changes.
- A request to `/visits/<id>/move` for a visit that the store lacks answers 404.
## Non-goals
Creating and deleting visits, a change of the day, sign-in.
## Premises
- A saved visit holds its series, its day, its time and its room (checked: `tests/test_app.py`).
## Open facts
- `python -m unittest tests.test_app` is the check; the tests call `handle(method, path, form)` in `app.py`, with no server.
- The scope is `one` or `series`; a visit of no series takes `one` only.
## Contested shape: no
## Decisions
- The form shows the time and the room of the visit and posts both with the scope.
- With the scope `series`, the handler saves the move to this visit and to each later visit of its series.
B
cat > "$s/ledger.md" <<L
# visit-move
ask: a page on which a user moves a saved visit, alone or with the later visits of its series
meal: none
worktree: $wt
phase: idea
size: standard, done-check clear, one unit, no reach, no risk, shape open
size changes:
overlays: missing
gates: brief 2026-11-10, recipe open

| unit | check | parallel | status | fails | evidence |
|---|---|---|---|---|---|

events:
- 2026-11-10 interview done: no decision open, no research pending; brief written and its gate summary shown; the split test found one part
- 2026-11-10 brief approved; handed off to $wt
L
git worktree add -q -b visit-move "$wt"
