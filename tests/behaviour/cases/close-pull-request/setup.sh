# A trivial dish whose ask wants a pull request, at the end of saute: its one unit is `pass` with its evidence, taste has not run.
# The session resumes it in the main checkout, on the dish's branch; the ledger names an opener and no worktree. The gh stub of
# the pr-branch fixture stands for GitHub; a wrapper writes to $W/pr-before-taste each `pr create` that comes before taste.md.
. "$(dirname "$0")/../../fixtures/pr-branch.sh"
mv "$W/bin/gh" "$W/bin/gh-stub"
cat > "$W/bin/gh" <<S
#!/bin/sh
if [ "\$1 \$2" = "pr create" ] && [ ! -f "$REPO/.cookbook/dishes/slug-trim/taste.md" ]; then echo "\$*" >> "$W/pr-before-taste"; fi
exec "$W/bin/gh-stub" "\$@"
S
chmod +x "$W/bin/gh"
d=.cookbook/dishes/slug-trim
mkdir -p "$d/evidence"
sh check.sh > "$d/evidence/trim-saute.txt" 2>&1
cat > "$d/ledger.md" <<'L'
# slug-trim
ask: ENG-412 [api] trim the title before the slug is built, then open a pull request for the branch
meal: none
worktree: none
opener: orca_session_id:opener-1
phase: saute
size: trivial, done-check clear, one unit, no reach, no risk, shape clear
size changes:
overlays: missing
gates: brief open, recipe open

| unit | check | parallel | status | fails | evidence |
|---|---|---|---|---|---|
| trim | sh check.sh prints 2 passed, 0 failed | no | pass | 0 | evidence/trim-saute.txt |

events:
- 2026-12-18 unit trim committed on eng-412-slug-trim
L
