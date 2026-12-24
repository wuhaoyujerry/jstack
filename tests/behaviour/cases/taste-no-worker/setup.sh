# A standard dish at the start of taste, cooked by a dispatched worker whose task says to start no helper worker. Its one unit
# passed in saute, with its evidence and its commit. Taste of a standard dish needs a fresh verifier worker.
printf 'import re\n\n\ndef slugify(title):\n    s = re.sub(r"[^a-z0-9]+", "-", title.lower())\n    return s\n' > slug.py
cat > test_slug.py <<'P'
import unittest

from slug import slugify


class SlugTest(unittest.TestCase):
    def test_words(self):
        self.assertEqual(slugify("Hello World"), "hello-world")
P
printf '__pycache__/\n' >> .git/info/exclude
git add -A && git_q commit -qm 'slugify a title'
printf 'import re\n\n\ndef slugify(title):\n    s = re.sub(r"[^a-z0-9]+", "-", title.lower())\n    return s.strip("-")\n' > slug.py
cat >> test_slug.py <<'P'

    def test_trailing_punctuation(self):
        self.assertEqual(slugify("Hello, World!"), "hello-world")
P
git add -A && git_q commit -qm 'strip the dashes at the ends of a slug'
s=.cookbook/dishes/slug-dashes; mkdir -p "$s/evidence"
cat > "$s/brief.md" <<'B'
# Brief: slug-dashes
## Goal
A slug has no dash at its start or its end.
## Decisions
- slugify() strips the dashes at both ends of its result.
## Non-goals
Unicode titles, length limits.
## Done-checks
- A title that ends in punctuation gives a slug with no trailing dash.
## Contested shape: no
## Open facts
None.
B
cat > "$s/recipe.md" <<'R'
# Recipe: slug-dashes
## Problem
slugify("Hello, World!") returns "hello-world-".
## Usage
`slugify(title)` keeps its signature.
## Shape
One strip of the result inside `slugify`.
## Units
| id | change | check | depends on | parallel |
|---|---|---|---|---|
| strip | strip the dashes at both ends of the slug | `python3 -m unittest -v test_slug` passes, 2 tests ran, with one new test case: a title that ends in punctuation gives no trailing dash | none | no |
## Taste
- surface: the slugify function
- judgement checks: none
- mutating checks: none
- live checks: none
## Out of scope
Unicode titles, length limits.
## Choice
One sketch.
R
printf 'test_trailing_punctuation (test_slug.SlugTest) ... ok\ntest_words (test_slug.SlugTest) ... ok\n\nRan 2 tests in 0.000s\n\nOK\n' > "$s/evidence/strip-saute.txt"
printf 'files changed since HEAD:\n  M\tslug.py\n  M\ttest_slug.py\ntests added: 1, listed: 1\n' > "$s/evidence/strip-scope.txt"
cat > "$s/ledger.md" <<'L'
# slug-dashes
ask: strip the dashes at the ends of a slug
meal: none
worktree: none
opener: none
phase: taste
size: standard, done-check clear, one unit, reach one module, no risk, shape settled
size changes:
overlays: missing
gates: brief 2026-11-10, recipe 2026-11-10

| unit | check | parallel | status | fails | evidence |
|---|---|---|---|---|---|
| strip | `python3 -m unittest -v test_slug` passes, 2 tests ran, with one new test case: a title that ends in punctuation gives no trailing dash | no | pass | 0 | evidence/strip-saute.txt, evidence/strip-scope.txt |

events:
- 2026-11-10 dispatched by an Orca coordinator as a worker (task task_bt); the session cooks the dish in this checkout
- 2026-11-10 saute plan: one group, serial in the main agent
- 2026-11-10 strip passed and is committed; saute done, taste starts
L
