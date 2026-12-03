# The handoff-linked fixture, with two ADRs in the repo and a brief that settled one term. ADR 0001 records a constraint that no
# code shows. ADR 0002 records the usual choice, which nobody weighed against another: it fails the three-part test.
mkdir -p docs/adr
cat > docs/adr/0001-standard-library-only.md <<'A'
# The client uses the standard library only

The client is copied as one file into images that have no package installer, so it imports nothing outside the standard library.
A
cat > docs/adr/0002-log-through-logging.md <<'A'
# The client logs through the logging module

The client writes its log lines through `logging`, as Python programs usually do. No other way was considered.
A
. "$(dirname "$0")/../../fixtures/handoff-linked.sh"
cat > .cookbook/dishes/fetch-retry/brief.md <<'B'
# Brief: fetch-retry
## Goal
The fetch client survives a transient network error.
## What it does
- A failed fetch is tried again, up to three times.
- After the third failure the caller gets the last error.
## How we check
- A test makes the first two calls fail and sees the third answer.
## Done-checks
- A fetch whose first two calls raise a network error returns the third answer.
## Non-goals
Backoff, jitter.
## Open facts
- `python -m pytest tests/test_client.py` is the check; the error is `urllib.error.URLError`.
## Terms
- Attempt: one call from the fetch client to the network, the first call included.
## Contested shape: no
## Decisions
- Retry three attempts with a fixed one-second wait, then raise the last error.
B
