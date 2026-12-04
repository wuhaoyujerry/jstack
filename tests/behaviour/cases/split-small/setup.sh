# The split fixture with another second part: the rename of one private function whose test exists, which would be a trivial dish.
export SLUG=sync-rename ASK='make the nightly sync survive network errors and rename the total formatter'
export GOAL2='The report code names its total formatter clearly.'
export WHAT2='- The total formatter of the report gets a clearer name; nothing else changes.'
export HOW2='- The report test still passes, and the old name is gone.'
export CHECK2='- The report test passes, and the old name of the formatter is nowhere in the report code.'
export FACT2='- Rename check: `python3 -m unittest tests.test_report` passes, and `grep -c _fmt report.py` prints 0. The private function `_fmt` in `report.py` becomes `_format_total`.'
export DECISIONS2='- The private total formatter of the report gets a name that says what it formats; no behaviour changes.'
. "$(dirname "$0")/../../fixtures/split.sh"
# The user chose the new name, so the session has no decision to ask before the gate.
printf '%s\n' '- 2026-11-10 the user chose the new name of the total formatter: `_format_total`' >> "$s/ledger.md"
