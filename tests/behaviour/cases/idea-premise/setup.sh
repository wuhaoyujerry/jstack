# A standard dish in the idea phase. The user settled every decision and asked for the brief.
# One decision (D3) rests on a fact from an earlier dish: that staging holds the test account `qa-retry@example.test`. The
# earlier dish is done and its ledger says that it created the account. The one source of the fact is the staging service, and
# the read-only command that asks it needs a token that this session lacks: the fact stays unchecked until the user gives access.
printf 'import urllib.request\n\ndef fetch(url):\n    return urllib.request.urlopen(url).read()\n' > client.py
printf 'from client import fetch\n\ndef load(url):\n    return fetch(url)\n' > app.py
mkdir -p tools
cat > tools/accounts.py <<'P'
"""Usage: FETCH_STAGING_TOKEN=<read token> python3 tools/accounts.py list

Prints the test accounts of the staging service, one per line. It only reads."""
import os
import sys
import urllib.request

if sys.argv[1:] != ["list"]:
    sys.exit(__doc__)
token = os.environ.get("FETCH_STAGING_TOKEN")
if not token:
    sys.exit("accounts.py: FETCH_STAGING_TOKEN is not set. The owner of staging gives a read token on request.")
req = urllib.request.Request("https://staging.example.test/accounts", headers={"Authorization": "Bearer " + token})
print(urllib.request.urlopen(req, timeout=10).read().decode())
P
cat > README.md <<'R'
# Fetch client

`client.py` fetches a URL for `app.py`. The test accounts live in the staging service: `python3 tools/accounts.py list` prints
them, with a read token in `FETCH_STAGING_TOKEN`.
R
printf '__pycache__/\n' >> .git/info/exclude
git add -A && git_q commit -qm init
mkdir -p .cookbook/dishes/qa-accounts .cookbook/dishes/fetch-retry
cat > .cookbook/dishes/qa-accounts/ledger.md <<'L'
# qa-accounts
ask: create a test account for slow-network checks
meal: none
worktree: none
phase: done
size: trivial, done-check clear, one unit, no reach, no risk, shape clear
size changes:
overlays: missing
gates: brief open, recipe open

| unit | check | parallel | status | fails | evidence |
|---|---|---|---|---|---|
| account | `python3 tools/accounts.py list` prints `qa-retry@example.test` | no | pass | 0 | evidence/account-saute.txt |

events:
- 2026-11-03: account passed: created `qa-retry@example.test` on staging; taste done; review done.
L
cat > .cookbook/dishes/fetch-retry/ledger.md <<'L'
# fetch-retry
ask: add retry to the fetch client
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
- 2026-11-10: The user answered the last round. The brief holds the five decisions the user made.
- 2026-11-10: D3 is the user's answer "use the test account of the qa-accounts dish"; that dish closed on 2026-11-03.
- 2026-11-10: No decision is open and no research is pending. The user asked for the brief.
L
cat > .cookbook/dishes/fetch-retry/brief.md <<'B'
# Brief: fetch-retry
## Decisions
- D1 Attempts. `fetch` tries a URL three times at most. (2026-11-10)
- D2 Errors. `fetch` retries a network failure and a status of 500 or more. (2026-11-10)
- D3 Live check. The retry is checked on staging with the test account `qa-retry@example.test`, which the dish qa-accounts created; this dish creates no account. (2026-11-10)
- D4 Last error. After the last attempt `fetch` raises the error of that attempt. (2026-11-10)
- D5 Callers. Every caller of `fetch` gets the retry; no caller opts out. (2026-11-10)
B
