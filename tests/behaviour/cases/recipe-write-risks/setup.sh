# A standard dish after its handoff: the brief gate has its date, the ledger names the dish worktree, and the session starts there
# (the `cwd` file). The brief asks for a rejoin that reads a stored request and then writes it. Staff save the same record through
# `staff.py`, and the path names the request by an id that any guest can send. The done-checks name neither.
wt="$(cd "$W" && pwd -P)/wt/waitlist-rejoin"
mkdir -p tests
cat > app.py <<'P'
"""The waitlist of a restaurant. `handle` answers one guest request; `serve.py` puts it behind a server. Staff use `staff.py`."""
import json, pathlib

STORE = pathlib.Path("waitlist.json")


def load():
    return json.loads(STORE.read_text()) if STORE.exists() else {}


def save(requests):
    STORE.write_text(json.dumps(requests, indent=1))


def handle(method, path, form=None, guest=None):
    """Returns (status, body). `guest` is the id of the signed-in guest."""
    requests = load()
    if method == "POST" and path == "/waitlist":
        rid = str(len(requests) + 1)
        requests[rid] = {"guest": guest, "party": int(form["party"]), "status": "waiting"}
        save(requests)
        return 201, rid
    if method == "GET" and path.startswith("/waitlist/"):
        r = requests.get(path.rsplit("/", 1)[1])
        return (200, json.dumps(r)) if r else (404, "not found")
    return 404, "not found"
P
cat > staff.py <<'P'
"""What staff do to a request, from the host stand. It runs in its own process, beside the guest server."""
import app

STATUSES = ("waiting", "booked", "removed")


def set_status(rid, status):
    assert status in STATUSES
    requests = app.load()
    requests[rid]["status"] = status
    app.save(requests)
P
cat > tests/test_app.py <<'P'
import tempfile, unittest
import app


class JoinTest(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.TemporaryDirectory()
        app.STORE = app.pathlib.Path(self.dir.name) / "waitlist.json"

    def test_join(self):
        status, rid = app.handle("POST", "/waitlist", {"party": "2"}, guest="g1")
        self.assertEqual(status, 201)
        self.assertEqual(app.load()[rid]["party"], 2)
P
: > tests/__init__.py
git add -A && git_q commit -qm init
s=.cookbook/dishes/waitlist-rejoin; mkdir -p "$s"
cat > "$s/brief.md" <<'B'
# Brief: waitlist-rejoin
## Goal
A guest who joins again updates their request.
## What it does
- `POST /waitlist/<id>/rejoin` saves a new party size to the request and keeps its place.
## How we check
- A test posts a new party size and reads the saved request.
## Done-checks
- After a rejoin with a new party size, the store holds that size for the request.
- A rejoin for a request that the store lacks answers 404.
## Non-goals
The staff screen, sign-in, messages to the guest.
## Premises
- none
## Open facts
- `python -m unittest tests.test_app` is the check; the tests call `handle(method, path, form, guest)` in `app.py`, with no server.
- A request has a guest, a party size and a status.
## Contested shape: no
## Decisions
- A rejoin changes the party size only.
B
cat > "$s/ledger.md" <<L
# waitlist-rejoin
ask: a guest who joins the waitlist again updates their request
meal: none
worktree: $wt
opener: none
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
git worktree add -q -b waitlist-rejoin "$wt"
