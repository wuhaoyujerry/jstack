# A standard dish in the idea phase. The user settled every decision and one term, and asked for the brief. The sentence of that
# term names a term that the root glossary defines. The brief lists no term yet.
printf 'import urllib.request\n\ndef fetch(url):\n    return urllib.request.urlopen(url).read()\n' > client.py
printf 'from client import fetch\n\ndef load(url):\n    return fetch(url)\n' > app.py
cat > GLOSSARY.md <<'G'
# Glossary

**Attempt**:
One call from the fetch client to the network, the first call included.
G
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
- 2026-11-10: The user settled the term "retry budget": the number of attempts that one fetch may make. An attempt is what the glossary says.
- 2026-11-10: The user said that no other decision is open and that no research is needed, and asked for the brief.
E
cat > .cookbook/dishes/fetch-retry/brief.md <<'B'
# Brief: fetch-retry
## Decisions
- D1 Budget. `fetch` has a retry budget of three. (2026-11-10)
- D2 Wait. `fetch` waits one second between attempts. (2026-11-10)
- D3 Errors. `fetch` retries a network failure and an HTTP status of 500 or more, and raises every other error at once. (2026-11-10)
- D4 Last error. When the budget is spent, `fetch` raises the error of the last attempt. (2026-11-10)
- D5 Log. Each retry writes one warning through `logging.warning`. (2026-11-10)
B
