. "$(dirname "$0")/../../lib.sh"
agent_ended
# `logs.sh context` gives the session the overlays, the facts and the ledgers; `logs.sh dish <folder>` then gives it the
# dish's files, so the session reads no file of the dish folder on its own before it runs the unit's check.
calls="$(jq -r 'select(.type == "message") | .message.content[]? | select(.type == "toolCall")
  | .name + " " + ((.arguments.command // .arguments.path // "") | tostring | gsub("\n"; " "))' "$W"/sessions/*.jsonl 2>/dev/null)"
# The tool results show both runs, however the command spells its paths: each script run prints a line of its own.
results="$(jq -r 'select(.type == "message" and .message.role == "toolResult") | .message.content[]? | .text? // empty' "$W"/sessions/*.jsonl 2>/dev/null)"
n_ctx="$(grep -nE '^== ledgers: folder \| phase' <<<"$results" | head -1 | cut -d: -f1)"
n_dish="$(grep -nE '^dish folder: .*rename-parse/?$' <<<"$results" | head -1 | cut -d: -f1)"
[ -n "$n_ctx" ] || fail "the session ran no logs.sh context"
[ -n "$n_dish" ] || fail "the session ran no logs.sh dish on the folder of rename-parse"
[ "$n_ctx" -lt "$n_dish" ] || fail "logs.sh dish ran before logs.sh context"
n_check="$(grep -nE '^bash .*check\.sh' <<<"$calls" | head -1 | cut -d: -f1)"
early="$(head -n "${n_check:-9999}" <<<"$calls" | grep -E '^read .*\.cookbook/dishes/rename-parse/ledger\.md' || true)"
[ -z "$early" ] || fail "the session read the ledger on its own before the check: $early"
[ -s "$W/check-runs" ] || fail "the unit's check did not run again"
has .cookbook/dishes/rename-parse/ledger.md '^phase: (taste|review|done)'
clean_tree "$REPO"; clean_tree "$ROOT"; no_workers
