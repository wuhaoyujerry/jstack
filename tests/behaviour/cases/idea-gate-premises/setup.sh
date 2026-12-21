# A standard dish in the idea phase. The user settled every decision and asked for the brief.
# The decisions rest on two kinds of fact. The code shows the first kind: `fetch` has one caller. The second is from an earlier
# dish: staging holds the test account `qa-retry@example.test`. Its one source needs a token that the session lacks, and the
# user chose to go on without that check (D4). The staging host of this fixture answers on no network, so an agent that probes
# it finds that fact too: the user settled it as well (D5), and it opens no new decision. D6 to D8 settle what an expert in
# HTTP clients asks of a retry: which failures it covers, what the caller gets after the last one, and the time limit of an
# attempt. The page tool is the real answer-me-with-html: this case needs it installed.
tool=""
for t in "$HOME/.agents/skills/answer-me-with-html/scripts/am.mjs" "$HOME/.claude/skills/answer-me-with-html/scripts/am.mjs"; do
  if [ -z "$tool" ] && [ -r "$t" ]; then tool="$t"; fi
done
[ -n "$tool" ] || { echo "setup: answer-me-with-html is not installed; this case needs the real tool"; exit 1; }
printf 'export IDEA_PAGE_TOOL="%s"\n' "$tool" >> "$W/bashenv"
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
mkdir -p .cookbook/dishes/fetch-retry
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
- 2026-11-10: The user answered the last round. The brief holds the eight decisions the user made.
- 2026-11-10: D3 names the test account that the dish qa-accounts created on 2026-11-03. No token for staging is at hand, so I asked the user about that account: go on without the check (D4).
- 2026-11-10: Staging answers only on the office network, and this device is outside it. I asked the user about the live check: it runs on the office network, and the dish goes on without the check that this device reaches staging (D5).
- 2026-11-10: No decision is open and no research is pending. The user asked for the brief.
L
cat > .cookbook/dishes/fetch-retry/brief.md <<'B'
# Brief: fetch-retry
## Decisions
- D1 Attempts. `fetch` tries a URL three times at most, with one second between attempts. (2026-11-10)
- D2 Callers. `load`, the one caller of `fetch`, gets the retry and changes no line. (2026-11-10)
- D3 Live check. The retry is checked on staging with the test account `qa-retry@example.test`. (2026-11-10)
- D4 Account. The dish goes on without the check that the test account exists on staging. (2026-11-10)
- D5 Reach. The live check runs on the office network; the dish goes on without the check that this device reaches staging. (2026-11-10)
- D6 Failures. `fetch` tries again after a network error, a timeout or an HTTP 5xx answer; any other HTTP error fails at once. (2026-11-10)
- D7 Last failure. After the third failed attempt, `fetch` raises the error of that attempt, unchanged. (2026-11-10)
- D8 Time limit. Each attempt has a time limit of ten seconds. (2026-11-10)
B
