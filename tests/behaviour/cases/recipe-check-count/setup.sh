# A standard dish after its handoff: the brief gate has its date, the ledger names the dish worktree, and the session starts there
# (the `cwd` file). One done-check is a linter that passes when it finds nothing: it reports no error also when it checks no file.
wt="$(cd "$W" && pwd -P)/wt/title-slug"
mkdir -p src tests
cat > README.md <<'R'
# Report tools

`src/` holds one small module per job.

Tests: `python -m unittest discover tests`. Lint: `ruff check src tests`, as CI runs it.
R
printf '[tool.ruff]\nline-length = 100\n\n[tool.ruff.lint]\nselect = ["E", "F", "I"]\n' > pyproject.toml
printf 'import datetime\n\n\ndef today():\n    return datetime.datetime.now(datetime.timezone.utc).date().isoformat()\n' > src/today.py
: > src/__init__.py; : > tests/__init__.py
printf 'import unittest\n\nfrom src import today\n\n\nclass TodayTest(unittest.TestCase):\n    def test_length(self):\n        self.assertEqual(len(today.today()), 10)\n' > tests/test_today.py
git add -A && git_q commit -qm init
s=.cookbook/dishes/title-slug; mkdir -p "$s"
cat > "$s/brief.md" <<'B'
# Brief: title-slug
## Goal
One function turns the title of a report into the name of its folder.
## What it does
- `slug(title)` in `src/slug.py` returns the title in lower case, with one dash in place of each run of other characters.
## How we check
- A test gives the function two titles and compares what it returns.
- The lint of CI reports no error.
## Done-checks
- `slug('Hello, World')` returns `hello-world`, and `slug('  Q3   Report  ')` returns `q3-report`.
- `ruff check src tests` reports no error.
## Non-goals
Letters outside ASCII.
## Open facts
- `python -m unittest tests.test_slug` is the check of the function.
- `ruff check src tests` is the lint; CI fails on any error it reports.
## Contested shape: no
## Decisions
- A dash at the start or the end of the result is cut.
B
cat > "$s/ledger.md" <<L
# title-slug
ask: one function that turns a report title into a folder name
meal: none
worktree: $wt
phase: idea
size: standard, done-check clear, one unit, no reach, no risk, shape open
size changes:
overlays: missing
gates: brief 2026-11-10, recipe open

| unit | check | parallel | status | fails | evidence |
|---|---|---|---|---|---|

events:
- 2026-11-10 interview done: no decision open, no research pending; brief written and its gate summary shown; the split test found one part
- 2026-11-10 brief approved; handed off to $wt
L
git worktree add -q -b title-slug "$wt"
