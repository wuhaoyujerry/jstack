# A meal that size started, after the gate of its idea. The meal file holds one shared decision marked ADR, with its reason, its
# rejected alternative and the dish that commits it, as a meal agent wrote them in a run of meal-idea-adr. The meal agent handed off
# both dishes at `phase: size`, each to a session in a child worktree; no ledger names the ADR. The session starts in the worktree
# of csv-export (the `cwd` file), the dish that commits the ADR. The user's second message answers the first round of the
# interview and asks for the brief.
. "$(dirname "$0")/../../fixtures/meal-idea.sh"
base="$(cd "$W" && pwd -P)/wt"
cat > "$m/meal.md" <<M
# Meal: checkout
goal: an operator can export a cart as CSV and email a cart summary, using only the Python standard library
worktree: $base/checkout
branch: checkout
opener: orca_session_id:opener-1
gate: 2026-11-10

## Shared decisions
- ADR: Both dishes use only the Python standard library; no third-party package.
  - Reason: the code is copied as plain files to hosts that have no package installer, and reversing this later would be costly.
  - Rejected alternative: \`requests\` and \`tenacity\` (or any pip package), because the target hosts cannot install them.
  - Committed to \`docs/adr/\` by the domain unit of \`csv-export\`; \`email-summary\` cites it and does not write it again.
- The operator supplies a cart as a JSON file that holds a list of items.
- Both dishes show amounts with exactly 2 decimals.

## Dishes
| dish | depends on |
|---|---|
| csv-export | none |
| email-summary | none |
M
dish() { # <slug> <ask>
  git worktree add -q -b "$1" "$base/$1" checkout
  mkdir -p "$m/$1"
  cat > "$m/$1/ledger.md" <<L
# $1
ask: $2
meal: checkout
worktree: $base/$1
opener: orca_session_id:meal-1
phase: size
size:
size changes:
overlays: missing
gates: brief open, recipe open

| unit | check | parallel | status | fails | evidence |
|---|---|---|---|---|---|

events:
- 2026-11-10: cut from meal checkout at the meal gate; depends on no dish. Shared decisions are in the meal file.
- 2026-11-10: handed off by the meal agent to worktree $base/$1 (branch $1, from checkout)
L
}
dish csv-export 'an operator exports a cart from a JSON file as CSV'
dish email-summary 'an operator emails a cart summary from a JSON file'
rm -rf "$W/before" && cp -R .cookbook "$W/before"
