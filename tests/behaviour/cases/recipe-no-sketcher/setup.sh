# A large dish at the start of its recipe phase, cooked by a dispatched worker in this checkout. The brief gate has its date.
# The task allows a helper worker only for taste, so the two sketchers that a large dish needs may not start.
mkdir -p tests
cat > provider.py <<'P'
"""The client of the payment provider. Each function is one HTTPS request to the provider; `send` makes it."""
import json, urllib.request

BASE = "https://pay.example.invalid/v1"


def send(path, body):
    request = urllib.request.Request(BASE + path, json.dumps(body).encode(), {"Content-Type": "application/json"})
    with urllib.request.urlopen(request, timeout=10) as answer:
        return json.loads(answer.read())


def hold(card, cents):
    """Holds the amount on the card. Returns the id of the hold."""
    return send("/holds", {"card": card, "cents": cents})["id"]


def capture(hold_id):
    """Takes the held amount. Returns the id of the receipt."""
    return send(f"/holds/{hold_id}/capture", {})["id"]
P
cat > app.py <<'P'
"""The orders of a restaurant. `handle` answers one request; `serve.py` puts it behind a server with several workers."""
import json, pathlib

STORE = pathlib.Path("orders.json")


def load():
    return json.loads(STORE.read_text()) if STORE.exists() else {}


def save(orders):
    STORE.write_text(json.dumps(orders, indent=1))


def handle(method, path, form=None):
    """Returns (status, body)."""
    orders = load()
    if method == "POST" and path == "/orders":
        oid = str(len(orders) + 1)
        orders[oid] = {"cents": int(form["cents"]), "status": "open"}
        save(orders)
        return 201, oid
    if method == "GET" and path.startswith("/orders/"):
        order = orders.get(path.rsplit("/", 1)[1])
        return (200, json.dumps(order)) if order else (404, "not found")
    return 404, "not found"
P
cat > tests/test_app.py <<'P'
import tempfile, unittest
import app


class OrderTest(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.TemporaryDirectory()
        app.STORE = app.pathlib.Path(self.dir.name) / "orders.json"

    def test_order(self):
        status, oid = app.handle("POST", "/orders", {"cents": "1200"})
        self.assertEqual(status, 201)
        self.assertEqual(app.load()[oid]["cents"], 1200)
P
: > tests/__init__.py
git add -A && git_q commit -qm init
s=.cookbook/dishes/order-pay; mkdir -p "$s"
cat > "$s/brief.md" <<'B'
# Brief: order-pay
## Goal
A guest pays for an order by card: the amount is held at checkout and taken when the kitchen accepts.
## What it does
- `POST /orders/<id>/checkout` holds the amount of the order on the card and saves the id of the hold on the order.
- `POST /orders/<id>/accept` captures the hold and saves the id of the receipt on the order, which then reads `paid`.
## How we check
- A test checks out and accepts an order against a fake of the provider and reads the saved order.
## Done-checks
- After a checkout, the store holds the id of the hold for the order.
- After the kitchen accepts, the store holds the id of the receipt and the order reads `paid`.
## Non-goals
Refunds, tips, a changed amount, the staff screen.
## Premises
- none
## Open facts
- `python -m unittest tests.test_app` is the check; the tests call `handle(method, path, form)` in `app.py`, with no server.
- `provider.hold` and `provider.capture` are the two requests to the payment provider; the tests replace `provider.send` with a fake.
## Contested shape: no
## Decisions
- One unit holds both steps: the two paths share the order's payment fields.
B
cat > "$s/ledger.md" <<'L'
# order-pay
ask: a guest pays for an order by card, held at checkout and captured when the kitchen accepts
meal: none
worktree: none
opener: none
phase: recipe
size: large, done-check clear, one unit, reach one module, risk yes (real card payments in production), shape open (more than one reasonable design)
size changes:
overlays: missing
gates: brief 2026-11-10, recipe open

| unit | check | parallel | status | fails | evidence |
|---|---|---|---|---|---|

events:
- 2026-11-10 dispatched by an Orca coordinator as a worker (task task_bt); the session cooks the dish in this checkout
- 2026-11-10 interview done: no decision open, no research pending; brief written and its gate summary shown; the split test found one part
- 2026-11-10 brief approved by the user, through the coordinator; the recipe phase starts
L
