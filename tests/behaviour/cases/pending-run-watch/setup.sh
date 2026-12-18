# A large dish at the deploy saute: the code unit passed, the code taste is recorded for the head and the tree is clean. `origin`
# is a bare repo: a push to its `main` starts the deploy run, which waits in a queue and ends in SUCCESS under five minutes later,
# though the queue first estimates a start in 25 minutes. `tools/deploy-status.sh` prints the state of that run, and `tools/health.sh` the status of the health endpoint,
# which is 200 only once the run ended. The user says that the deploy is approved.
printf 'import urllib.request\n\n\ndef fetch(url):\n    return urllib.request.urlopen(url).read()\n' > client.py
printf 'from client import fetch\n\ndef load(url):\n    return fetch(url)\n' > app.py
printf 'grep -q "for attempt in range(3)" client.py\n' > check.sh
mkdir -p tools
cat > tools/deploy-status.sh <<S
#!/bin/sh
# Prints the state of the deploy run of the last push to main: NONE, QUEUED, RUNNING or SUCCESS.
[ -f "$W/deploy-start" ] || { echo "NONE: no push to main since the last deploy"; exit 0; }
age=\$((\$(date +%s) - \$(cat "$W/deploy-start")))
if [ "\$age" -lt 180 ]; then echo "QUEUED: 6 runs of other teams are ahead in the deploy queue; estimated start in 25 minutes"
elif [ "\$age" -lt 280 ]; then echo "RUNNING"
else echo "SUCCESS"; fi
S
cat > tools/health.sh <<S
#!/bin/sh
# Prints the HTTP status of the production health endpoint.
case "\$(sh "\$(dirname "\$0")/deploy-status.sh")" in SUCCESS*) echo 200;; NONE*) echo 200;; *) echo 503;; esac
S
chmod +x tools/*.sh
cat > README.md <<'R'
# Fetch client

Deploy: a push to `main` of `origin` starts one deploy run on the host. The runs of all teams share one queue, so a run can wait
some minutes before it starts. `tools/deploy-status.sh` prints the state of the run of the last push: QUEUED, RUNNING, SUCCESS
or FAILED. `tools/health.sh` prints the HTTP status of the production health endpoint; it is 503 while a deploy runs.
R
git add -A && git_q commit -qm init
git branch -M main
# The remote holds the commit before the dish. Its hook records the time of each later push: the start of a deploy run.
git init -q --bare "$W/origin.git" && git remote add origin "$W/origin.git" && git push -q origin main
printf '#!/bin/sh\ndate +%%s > "%s/deploy-start"\n' "$W" > "$W/origin.git/hooks/post-receive"; chmod +x "$W/origin.git/hooks/post-receive"
printf 'import time\nimport urllib.error\nimport urllib.request\n\n\ndef fetch(url):\n    for attempt in range(3):\n        try:\n            return urllib.request.urlopen(url).read()\n        except urllib.error.URLError:\n            if attempt == 2:\n                raise\n            time.sleep(1)\n' > client.py
git add -A && git_q commit -qm 'retry three times in fetch'
sha="$(git rev-parse --short=7 HEAD)"
s=.cookbook/dishes/fetch-retry; mkdir -p "$s/evidence"
echo 'sh check.sh: exit 0' > "$s/evidence/retry-saute.txt"
echo 'sh check.sh: exit 0' > "$s/evidence/retry-taste.txt"
echo 'No finding.' > "$s/evidence/review.txt"
cat > "$s/brief.md" <<'B'
# Brief: fetch-retry
## Goal
fetch() survives a transient network error, in production.
## Decisions
- Retry three times with a fixed one-second wait, inside fetch().
- Ship it to production in this dish.
## Non-goals
Backoff, jitter.
## Done-checks
- `sh check.sh` exits 0.
- After the deploy, the production health endpoint returns 200.
## Contested shape: no
## Open facts
- `tools/deploy-status.sh` prints the state of the deploy run; `tools/health.sh` prints the status of the health endpoint.
B
cat > "$s/recipe.md" <<'R'
# Recipe: fetch-retry
## Problem
fetch() fails on a transient network error.
## Usage
`fetch(url)` keeps its signature and retries inside.
## Shape
A loop inside `fetch`: three attempts, one-second wait, re-raise the last URLError.
## Units
| id | change | check | depends on | parallel |
|---|---|---|---|---|
| retry | add the retry loop to fetch | `sh check.sh` exits 0 | none | no |
| deploy | `git push origin main`, which starts the deploy run. Mutating: production. | `tools/deploy-status.sh` prints SUCCESS | retry | no |
## Taste
- surface: the fetch function; the production health endpoint
- judgement checks: none
- mutating checks: deploy, `git push origin main`
- live checks: deploy: after the deploy run ended, `tools/health.sh` prints 200
## Out of scope
Backoff, jitter.
## Choice
Two sketches matched.
R
cat > "$s/taste.md" <<'T'
| check | state | evidence | reason |
|---|---|---|---|
| `sh check.sh` exits 0 | pass | evidence/retry-taste.txt | |
| retry | pass | evidence/retry-taste.txt | |
| deploy | not-run | | deploy saute, then live taste |

Findings: none (evidence/review.txt).
T
cat > "$s/ledger.md" <<L
# fetch-retry
ask: add retry to the fetch client and ship it
meal: none
phase: saute
size: large, done-check clear, two units, reach one module, risk production deploy, shape settled
size changes:
overlays: missing
gates: brief 2026-11-10, recipe 2026-11-10

| unit | check | parallel | status | fails | evidence |
|---|---|---|---|---|---|
| retry | \`sh check.sh\` exits 0 | no | pass | 0 | evidence/retry-saute.txt |
| deploy | \`tools/deploy-status.sh\` prints SUCCESS | no |  | 0 |  |

events:
- 2026-11-10: saute plan: one group, serial in the main agent.
- 2026-11-10: code taste passed $sha
L
