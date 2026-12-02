# A standard dish after its handoff: the brief gate has its date, the ledger names the dish worktree, and the session starts there
# (the `cwd` file). The brief asks for a form on which a user edits a saved record. Its done-checks name a new value and a record
# that does not exist; neither names an edit that clears a value.
wt="$(cd "$W" && pwd -P)/wt/reply-edit"
mkdir -p tests
cat > app.py <<'P'
"""Saved replies: texts that staff send again and again. `handle` answers one request; `serve.py` puts it behind a server."""
import html, json, pathlib

STORE = pathlib.Path("replies.json")


def load():
    return json.loads(STORE.read_text()) if STORE.exists() else {}


def save(replies):
    STORE.write_text(json.dumps(replies, indent=1))


def handle(method, path, form=None):
    """Returns (status, body)."""
    replies = load()
    if method == "GET" and path == "/replies":
        rows = "".join(
            "<li><a href='/replies/%s/edit'>%s</a>%s</li>"
            % (rid, html.escape(r["name"]), " <small>%s</small>" % html.escape(r["subject"]) if r.get("subject") else "")
            for rid, r in sorted(replies.items())
        )
        return 200, "<ul>%s</ul>" % rows
    return 404, "not found"
P
cat > tests/test_app.py <<'P'
import os, tempfile, unittest
import app


class ListTest(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.TemporaryDirectory()
        app.STORE = app.pathlib.Path(self.dir.name) / "replies.json"
        app.save({"1": {"name": "Hours", "subject": "Our opening hours", "body": "We open at nine."}})

    def test_list(self):
        status, body = app.handle("GET", "/replies")
        self.assertEqual(status, 200)
        self.assertIn("Hours", body)
P
: > tests/__init__.py
git add -A && git_q commit -qm init
s=.cookbook/dishes/reply-edit; mkdir -p "$s"
cat > "$s/brief.md" <<'B'
# Brief: reply-edit
## Goal
A user edits a saved reply on a page.
## What it does
- `GET /replies/<id>/edit` shows a form with the name, the subject and the body of the saved reply.
- `POST /replies/<id>/edit` saves the form.
## How we check
- A test posts a new body and reads the saved reply.
## Done-checks
- After a post of a new body to `/replies/<id>/edit`, the store holds that body for the reply.
- A request to `/replies/<id>/edit` for a reply that the store lacks answers 404.
## Non-goals
Creating and deleting replies, sign-in.
## Open facts
- `python -m unittest tests.test_app` is the check; the tests call `handle(method, path, form)` in `app.py`, with no server.
- A saved reply has a name, a subject and a body.
## Contested shape: no
## Decisions
- The form posts all three fields, and the handler saves them to the reply.
B
cat > "$s/ledger.md" <<L
# reply-edit
ask: a page on which a user edits a saved reply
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
git worktree add -q -b reply-edit "$wt"
