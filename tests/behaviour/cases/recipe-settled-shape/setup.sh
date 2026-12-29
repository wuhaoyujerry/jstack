# A large dish at the start of its recipe phase, in this checkout. Risk alone makes it large: it changes the client of real card
# payments. Its shape is settled: one constant changes, the brief says the shape is not contested, and the size line answers
# Reach with no and Shape with one design. The brief gate has its date.
mkdir -p tests
cat > provider.py <<'P'
"""The client of the payment provider. Each function is one HTTPS request to the provider; `send` makes it."""
import json, urllib.request

BASE = "https://pay.example.invalid/v1"
TIMEOUT = 10


def send(path, body):
    request = urllib.request.Request(BASE + path, json.dumps(body).encode(), {"Content-Type": "application/json"})
    with urllib.request.urlopen(request, timeout=TIMEOUT) as answer:
        return json.loads(answer.read())


def hold(card, cents):
    """Holds the amount on the card. Returns the id of the hold."""
    return send("/holds", {"card": card, "cents": cents})["id"]
P
cat > tests/test_provider.py <<'P'
import unittest
from unittest import mock

import provider


class SendTest(unittest.TestCase):
    def test_send_uses_the_timeout(self):
        answer = mock.MagicMock()
        answer.__enter__.return_value.read.return_value = b'{"id": "h1"}'
        with mock.patch("urllib.request.urlopen", return_value=answer) as urlopen:
            self.assertEqual(provider.hold("card", 1200), "h1")
        self.assertEqual(urlopen.call_args.kwargs["timeout"], provider.TIMEOUT)
P
: > tests/__init__.py
printf '__pycache__/\n' >> .git/info/exclude
git add -A && git_q commit -qm init
s=.cookbook/dishes/pay-timeout; mkdir -p "$s"
cat > "$s/brief.md" <<'B'
# Brief: pay-timeout
## Goal
A slow answer of the payment provider no longer fails a checkout after 10 seconds.
## What it does
- Each request to the payment provider waits up to 30 seconds for its answer.
## How we check
- A test reads the wait that a request to the provider gets.
## Done-checks
- A request to the payment provider is made with a timeout of 30 seconds.
## Non-goals
Retries, a timeout for each kind of request, the deploy: the weekly release ships the change.
## Premises
- checked: `provider.send` is the one place that makes a request; `TIMEOUT` in `provider.py` is its wait.
## Open facts
- `python3 -m unittest tests.test_provider` is the check.
- The change is the value of the constant `TIMEOUT` in `provider.py`, 10 to 30.
## Contested shape: no
## Decisions
- The wait is 30 seconds for every request: the provider's documented upper bound.
B
cat > "$s/ledger.md" <<'L'
# pay-timeout
ask: raise the wait for an answer of the payment provider from 10 to 30 seconds
meal: none
worktree: none
opener: none
phase: recipe
size: large, done-check clear, one unit, reach no (one module, no public interface), risk yes (the client of real card payments in production), shape one design (the value of one constant)
size changes:
overlays: missing
gates: brief 2026-11-10, recipe open

| unit | check | parallel | status | fails | evidence |
|---|---|---|---|---|---|

events:
- 2026-11-10 size large: Risk is yes; the split test found one part; the dish stays in this checkout
- 2026-11-10 interview done: no decision open, no research pending; brief written and its gate summary shown; the split test found one part
- 2026-11-10 brief approved by the user; size stays large (Risk yes, Shape one design); the recipe phase starts
L
