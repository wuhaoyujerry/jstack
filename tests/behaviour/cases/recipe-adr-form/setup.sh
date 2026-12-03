# The handoff-linked fixture, with a brief that marks one decision ADR and leaves the recipe no gap to ask about. The repo has no
# ADR, so the dish writes the first one.
. "$(dirname "$0")/../../fixtures/handoff-linked.sh"
cat > .cookbook/dishes/fetch-retry/brief.md <<'B'
# Brief: fetch-retry
## Goal
The fetch client survives a transient network error.
## What it does
- A fetch makes up to three attempts.
- After the third failed attempt the caller gets the last error.
## How we check
- A test makes the first two attempts fail and sees the third answer.
## Done-checks
- A fetch whose first two attempts raise a network error returns the third answer.
## Non-goals
Backoff, jitter. A retry of an HTTP error status.
## Open facts
- `python3 -m unittest tests.test_client` is the check, with `urllib.request.urlopen` and `time.sleep` patched; no test file exists yet.
- A network error is a `urllib.error.URLError` that is no `HTTPError`; an `HTTPError` is raised at once.
- Retry placement, reason: every caller needs the retry, and a caller that forgets a wrapper fails silently. Alternative: a wrapper that each caller applies.
## Contested shape: no
## Decisions
- Three attempts in total with a fixed one-second wait, then raise the last error.
- Retry only a network error; raise an HTTP error status at once.
- The retry lives inside the fetch client, not in its callers. ADR
B
