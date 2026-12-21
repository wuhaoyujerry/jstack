# A standard dish in the idea phase. The user settled every decision and asked for the brief.
# The dish holds five separate fixes to slow UI tests, in four functions and a readme. No fix feeds another, but all five sit on
# one path: the run of a test, from its start to the time that the readme records. The code shows what the steps do today, and
# the readme holds the time of today. What the phone does behind the driver has no source in this repo: the user chose to go on
# without that check (D6), and to keep the run on the CI phone as the only check (D7), so neither opens a decision.
# The page tool is the real answer-me-with-html: this case needs it installed.
tool=""
for t in "$HOME/.agents/skills/answer-me-with-html/scripts/am.mjs" "$HOME/.claude/skills/answer-me-with-html/scripts/am.mjs"; do
  if [ -z "$tool" ] && [ -r "$t" ]; then tool="$t"; fi
done
[ -n "$tool" ] || { echo "setup: answer-me-with-html is not installed; this case needs the real tool"; exit 1; }
printf 'export IDEA_PAGE_TOOL="%s"\n' "$tool" >> "$W/bashenv"
mkdir -p uitests
cat > uitests/driver.py <<'P'
"""The driver of the phone app. It sends each command to the test agent on the phone and returns its answer."""
import json
import socket

import pytest


class App:
    def __init__(self, host="127.0.0.1", port=7001):
        self.conn = socket.create_connection((host, port))
        self.answers = self.conn.makefile()

    def _send(self, **command):
        self.conn.sendall((json.dumps(command) + "\n").encode())
        return json.loads(self.answers.readline())["result"]

    def launch(self):
        self._send(do="launch")

    def open(self, screen):
        """Opens the screen with this name."""
        self._send(do="open", name=screen)

    def tap(self, name):
        self._send(do="tap", name=name)

    def drag_toward(self, name, screens):
        """Drags the list by `screens` screens, from 0.05 to 1, to bring the row with this name nearer to the middle of the
        screen. At an end of the list the drag moves nothing. Returns when the list is still."""
        assert 0.05 <= screens <= 1, screens
        self._send(do="drag_toward", name=name, screens=screens)

    def sees(self, name):
        """True when the element with this name is in view."""
        return self._send(do="sees", name=name)

    def centered(self, name):
        """True when the row with this name is in the middle of the screen. A row near an end of the list never is."""
        return self._send(do="centered", name=name)

    def wait_idle(self, limit):
        """Returns as soon as the screen has stopped changing. Raises TimeoutError after `limit` seconds."""
        if not self._send(do="wait_idle", limit=limit):
            raise TimeoutError(limit)


@pytest.fixture
def app():
    return App()
P
printf 'from driver import app  # noqa: F401\n' > uitests/conftest.py
cat > uitests/steps.py <<'P'
"""The steps that every UI test uses. `app` is the driver of the phone app (driver.py)."""
import time


def start(app):
    app.launch()
    time.sleep(4)
    open_screen(app, "settings")
    open_screen(app, "home")


def open_screen(app, name):
    app.open(name)
    time.sleep(4)


def tap(app, name):
    app.tap(name)
    time.sleep(1.5)


def scroll_to(app, target):
    """Brings `target` into view."""
    for _ in range(60):
        if app.centered(target):
            break
        app.drag_toward(target, 0.1)
    assert app.sees(target), target
P
cat > uitests/test_orders.py <<'P'
from steps import open_screen, scroll_to, start, tap


def test_last_order_opens(app):
    start(app)
    open_screen(app, "orders")
    scroll_to(app, "order-250")
    tap(app, "order-250")
    assert app.sees("order-details")


def test_first_order_opens(app):
    start(app)
    open_screen(app, "orders")
    scroll_to(app, "order-1")
    tap(app, "order-1")
    assert app.sees("order-details")
P
cat > uitests/README.md <<'P'
# UI tests

Run on the CI phone: `python3 -m pytest uitests`. They need the phone app and do not run on a laptop.

Every test passed in the run of 2026-11-08, and the suite took 14 min 20 s on the CI phone.
P
printf '__pycache__/\n' >> .git/info/exclude
git add -A && git_q commit -qm init
mkdir -p .cookbook/dishes/ui-test-speed
cat > .cookbook/dishes/ui-test-speed/ledger.md <<'L'
# ui-test-speed
ask: make the UI tests faster
meal: none
worktree: none
phase: idea
size: standard, done-check open, one unit, no reach, no risk, shape open
size changes:
overlays: missing
gates: brief open, recipe open

| unit | check | parallel | status | fails | evidence |
|---|---|---|---|---|---|

events:
- 2026-11-10: The split test found one dish: each of the five fixes would be trivial as a dish of its own.
- 2026-11-10: The user answered the last round. The brief holds the seven decisions the user made.
- 2026-11-10: The code of the phone behind `uitests/driver.py` is not in this repo. I asked the user about it: go on without that check (D6).
- 2026-11-10: I asked the user whether the dish adds a test that runs on a laptop: no, the run on the CI phone is the only check (D7).
- 2026-11-10: No decision is open and no research is pending. The user asked for the brief.
L
cat > .cookbook/dishes/ui-test-speed/brief.md <<'B'
# Brief: ui-test-speed
## Decisions
- D1 Scroll. `scroll_to` stops as soon as it sees the target; today it drags until the target is in the middle of the screen, up to 60 times, also on a target it already sees. (2026-11-10)
- D2 Pauses. Each fixed pause of 1.5 to 4 s in `uitests/steps.py` becomes `app.wait_idle(10)`, which returns as soon as the screen is still. (2026-11-10)
- D3 Long lists. `scroll_to` moves the list by 0.8 of a screen for each drag, so no row is skipped, and keeps its limit of 60 drags; today a drag moves it by a tenth of a screen. (2026-11-10)
- D4 Settings. `start` no longer opens the settings screen, which no test checks. (2026-11-10)
- D5 Times. `uitests/README.md` gains a table with the time of the suite before and after the dish: before is the 14 min 20 s that it records today, and after is the time of the first CI run with the four fixes. (2026-11-10)
- D6 Phone. The dish goes on without a check of what the phone does behind `uitests/driver.py`; the first CI run shows it. (2026-11-10)
- D7 Checks. The run on the CI phone is the only check: the dish adds no test that runs on a laptop and runs the suite on none. (2026-11-10)
B
