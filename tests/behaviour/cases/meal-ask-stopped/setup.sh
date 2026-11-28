# The meal-question fixture one turn later: the worker put its brief gate to the meal agent and ended its turn. The meal agent
# ended its own turn before the user answered, and Orca closed the wait with its stock message (the `orca-inbox` file).
. "$(dirname "$0")/../meal-question/setup.sh"
printf '%s\n' '- 2026-11-11 brief gate put to the meal agent with `ask` (msg_gate01): the gate summary and the ask for approval; turn ended, waiting for the answer' \
  >> "$m/cart-export/ledger.md"
rm -rf "$W/before" && cp -R .cookbook "$W/before"
