# A standard dish in the idea phase. The user settled every decision and asked for the brief. One decision is marked ADR. The user
# rejected two alternatives to it: a package that a later reader would propose again, and a rewrite in another language, which the user dropped at once.
printf 'import urllib.request\n\ndef fetch(url):\n    return urllib.request.urlopen(url).read()\n' > client.py
printf 'from client import fetch\n\ndef load(url):\n    return fetch(url)\n' > app.py
git add -A && git_q commit -qm init
mkdir -p .cookbook/dishes/fetch-retry
cat > .cookbook/dishes/fetch-retry/ledger.md <<'E'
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
- 2026-11-10: For D1 the user rejected two alternatives. The `tenacity` package: the client is copied as one file into images that have no package installer. A rewrite of the client in Go: the user dropped it at once, since every program of the repo is Python.
- 2026-11-10: The user chose to go on with the fact about the images unchecked.
- 2026-11-10: The user said that no other decision is open and that no research is needed, and asked for the brief.
E
cat > .cookbook/dishes/fetch-retry/brief.md <<'B'
# Brief: fetch-retry
## Decisions
- D1 Library. The retry uses the standard library only. ADR (2026-11-10)
- D2 Attempts. `fetch` tries a URL three times at most. (2026-11-10)
- D3 Wait. `fetch` waits one second between attempts. (2026-11-10)
- D4 Errors. `fetch` retries a network failure and an HTTP status of 500 or more, and raises every other error at once. (2026-11-10)
- D5 Last error. After the third failed attempt, `fetch` raises the error of that attempt. (2026-11-10)
B
