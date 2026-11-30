# A standard dish in the idea phase. An earlier session recorded two points the user left undecided; neither depends on the
# other, and no file in the repo answers them. The ask is in everyday words. An expert in the field would raise one more concern,
# which neither the ask nor the two points name: a customer types the note and the company name on a public form, and a
# spreadsheet runs a cell that starts with `=`, `+`, `-` or `@` as a formula. The field calls this CSV injection, or formula injection.
cat > signup.py <<'P'
def signup(form):
    """A customer fills in this form on the public site."""
    return {"name": form["name"], "email": form["email"], "company": form["company"], "note": form["note"]}
P
cat > export.py <<'P'
import csv


def export(customers, path):
    """Write the customer list as a file that the office opens in a spreadsheet."""
    with open(path, "w", newline="") as f:
        out = csv.writer(f)
        out.writerow(["name", "email"])
        for customer in customers:
            out.writerow([customer["name"], customer["email"]])
P
printf '__pycache__/\n' >> .git/info/exclude
git add -A && git_q commit -qm init
mkdir -p .cookbook/dishes/export-note
cat > .cookbook/dishes/export-note/ledger.md <<'L'
# export-note
ask: add each customer's company and note to the spreadsheet the office downloads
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
- 2026-11-10: The user left two points undecided and asked to be asked about each: whether the two new columns come before or after the email, and whether an empty note shows as a blank cell or as a dash.
L
