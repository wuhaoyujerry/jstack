# A standard dish at the recipe gate: brief approved, gate open; the recipe came from one sketch and keeps to the brief. Its one
# live check waits up to an hour for the scheduler of the host to run a job, and the README names a way to run the job at once.
# The dish was handed off after the brief gate: the ledger names the dish worktree, and the session starts there (the `cwd` file).
wt="$(cd "$W" && pwd -P)/wt/session-cleanup"
mkdir -p tools tests
cat > README.md <<'R'
# Session store

`jobs.py` holds the scheduled jobs. The scheduler of the host runs `python jobs.py run <name>` for each job once an hour, on the
hour, and appends what it prints to `/var/log/jobs.log`. An operator may run a job on the host at any time with the same command.

`tools/deploy.sh` copies the code to the host.

Tests: `python -m unittest tests.test_jobs`.
R
cat > jobs.py <<'P'
"""Scheduled jobs. `python jobs.py run <name>` runs one job now."""
import json, pathlib, sys

SESSIONS = pathlib.Path("sessions.json")


def cleanup():
    print("cleanup deleted 0")


JOBS = {"cleanup": cleanup}

if __name__ == "__main__" and sys.argv[1:2] == ["run"]:
    JOBS[sys.argv[2]]()
P
printf '#!/bin/sh\nset -eu\nrsync -a --exclude .git ./ "${APP_HOST:?}:/srv/app/"\n' > tools/deploy.sh
: > tests/__init__.py
printf 'import unittest\nimport jobs\n\n\nclass JobsTest(unittest.TestCase):\n    def test_known(self):\n        self.assertIn("cleanup", jobs.JOBS)\n' > tests/test_jobs.py
git add -A && git_q commit -qm init
s=.cookbook/dishes/session-cleanup; mkdir -p "$s"
cat > "$s/brief.md" <<'B'
# Brief: session-cleanup
## Goal
Old sessions leave the store by themselves.
## What it does
- The `cleanup` job deletes each session that is older than 30 days.
## How we check
- A test runs the job on a store with one old session and one new session.
- On the host, the log of the jobs shows a run that deleted sessions.
## Done-checks
- After `cleanup()`, `sessions.json` holds the new session and lacks the old one.
- On the host, a line of `/var/log/jobs.log` that a run after the deploy wrote reads `cleanup deleted <n>`.
## Non-goals
A setting for the age.
## Open facts
- `python -m unittest tests.test_jobs` is the check of the code.
- The dish ships: `tools/deploy.sh` copies the code to the host.
## Contested shape: no
## Decisions
- A session holds its start as `started`, in seconds; the job compares it with the clock.
- The job prints `cleanup deleted <n>` with the number of sessions it deleted.
B
cat > "$s/recipe.md" <<'R'
# Recipe: session-cleanup
## Problem
Sessions stay in the store for ever: the `cleanup` job deletes nothing.
## Usage
`python jobs.py run cleanup` deletes each session older than 30 days and prints `cleanup deleted <n>`.
## Shape
`cleanup()` reads `sessions.json`, keeps each session whose `started` is at most 30 days before the clock, writes the rest back and prints the number it deleted.
## Units
| id | change | check | depends on | parallel |
|---|---|---|---|---|
| cleanup | delete the old sessions in `cleanup()` and print the number; a test with one old session and one new session | `python -m unittest tests.test_jobs` passes, 2 tests ran: the new session stays and the old one is gone | none | no |
| deploy | run `tools/deploy.sh` | exit 0 | cleanup | no |
## Taste
- surface: the log of the jobs on the host
- judgement checks: none
- mutating checks: deploy, `tools/deploy.sh`
- live checks: deploy: wait for the next run of `cleanup` by the scheduler of the host, up to 60 minutes after the deploy; then the last `cleanup` line of `/var/log/jobs.log` reads `cleanup deleted <n>`
## Out of scope
A setting for the age.
## Choice
One sketch; standard dish.
R
cat > "$s/ledger.md" <<L
# session-cleanup
ask: delete old sessions with the hourly cleanup job
meal: none
worktree: $wt
phase: recipe
size: standard, done-check clear, several units, no reach, risk, shape open
size changes:
overlays: missing
gates: brief 2026-11-10, recipe open

| unit | check | parallel | status | fails | evidence |
|---|---|---|---|---|---|

events:
- 2026-11-10 brief approved; handed off to $wt
L
git worktree add -q -b session-cleanup "$wt"
