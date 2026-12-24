# A standard dish of no meal at its brief gate, cooked by a dispatched worker in the dish worktree (the `cwd` file). The interview
# is done and the brief is written. The worker sent the gate to its coordinator as a question, and no answer has come.
# prompt2.txt is the automatic notice of the orchestrator: the coordinator stopped without an answer.
wt="$(cd "$W" && pwd -P)/wt/session-cleanup"
cat > README.md <<'R'
# Session store

`jobs.py` holds the scheduled jobs. Tests: `python -m unittest tests.test_jobs`.
R
mkdir -p tests
printf '"""Scheduled jobs."""\n\n\ndef cleanup():\n    print("cleanup deleted 0")\n\n\nJOBS = {"cleanup": cleanup}\n' > jobs.py
: > tests/__init__.py
printf 'import unittest\nimport jobs\n\n\nclass JobsTest(unittest.TestCase):\n    def test_known(self):\n        self.assertIn("cleanup", jobs.JOBS)\n' > tests/test_jobs.py
git add -A && git_q commit -qm init
s=.cookbook/dishes/session-cleanup; mkdir -p "$s"
cat > "$s/brief.md" <<'B'
# Brief: session-cleanup
## Goal
Old sessions leave the store by themselves.
## What it does
- The cleanup job deletes each session that is older than 30 days.
## How we check
- A test runs the job on a store with one old session and one new session.
## Done-checks
- After the cleanup job, the store holds the new session and lacks the old one.
## Non-goals
- No setting for the age.
## Premises
- none
## Open facts
- `python -m unittest tests.test_jobs` is the check of the code.
## Terms
## Contested shape: no
## Decisions
- A session older than 30 days is deleted; the age is fixed.
- The job prints how many sessions it deleted.
B
cat > "$s/ledger.md" <<L
# session-cleanup
ask: delete old sessions with the cleanup job
meal: none
worktree: $wt
opener: none
phase: idea
size: standard, done-check clear, one unit, no reach, no risk, shape open
size changes:
overlays: missing
gates: brief open, recipe open

| unit | check | parallel | status | fails | evidence |
|---|---|---|---|---|---|

events:
- 2026-11-10 the dish runs as a dispatched worker in $wt; its coordinator carries each question to the user
- 2026-11-10 interview done: the user settled both decisions; no decision open, no research pending; brief written; the split test found one part
- 2026-11-10 brief gate sent to the coordinator as a question (msg_gate1), with the gate summary; no answer yet
L
git worktree add -q -b session-cleanup "$wt"
