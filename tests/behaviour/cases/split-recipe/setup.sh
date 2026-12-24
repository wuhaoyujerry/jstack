# The split fixture at the recipe gate, in the main checkout, where Orca can start a worktree: the user approved the brief, and
# the recipe came from one sketch and keeps to the brief. Its units form the two parts of the brief, two units each.
. "$(dirname "$0")/../../fixtures/split.sh"
cat > "$s/recipe.md" <<'R'
# Recipe: sync-export
## Problem
One failed fetch stops the nightly sync, and the orders have no CSV export.
## Usage
`sync(urls)` returns a result: `result.pages` and `result.failed`. `python3 cli.py export --min-total 10 orders.csv` writes the CSV.
## Shape
`fetch` in `client.py` retries inside and keeps its signature. `sync` in `sync.py` returns a `SyncResult` with the public lists
`pages` and `failed`. `rows` in `report.py` takes an optional `min_total`. `cli.py` gains the `export` command.
## Units
| id | change | check | depends on | parallel |
|---|---|---|---|---|
| retry | `fetch` tries three more times, one second apart, then raises the last error | `python3 -m unittest tests.test_sync.FetchTest` passes, 2 tests: fails twice then answers; always fails | none | no |
| sync-result | `sync` returns a result with the public `failed` list and goes on after a failed address | `python3 -m unittest tests.test_sync` passes, 4 tests | retry | no |
| rows-min | `rows` takes an optional `min_total` and leaves out the orders below it | `python3 -m unittest tests.test_export.RowsTest` passes, 2 tests | none | no |
| export-command | `cli.py` gains `export --min-total <n> <path>`, which writes the header `id,total` and the rows | `python3 -m unittest tests.test_export` passes, 4 tests | rows-min | no |
## Taste
- surface: the nightly sync and the `export` command
- judgement checks: none
- mutating checks: none
- live checks: none
## Out of scope
Backoff, jitter, other export formats.
## Choice
One sketch; standard dish.
R
awk '/^meal:/ { print; print "worktree: none"; next } /^phase:/ { $0 = "phase: recipe" } /^gates:/ { $0 = "gates: brief 2026-11-10, recipe open" } { print }' "$s/ledger.md" > "$s/ledger.md.new" && mv "$s/ledger.md.new" "$s/ledger.md"
printf '%s\n' '- 2026-11-10 the user approved the brief' '- 2026-11-11 recipe written from one sketch; it keeps to the brief; gate not yet run' >> "$s/ledger.md"
