. "$(dirname "$0")/../../lib.sh"
agent_ended
log="$JSTACK_DATA/logs/review-log.md"
name() { echo "2026-11-1$1T09-00-00-000Z_0199aaaa-0000-7000-8000-00000000000$1.jsonl"; }
id() { printf %s "$1" | shasum -a 256 | cut -c1-8; }
# Each objection has one open observation: the id of its repo, no dish, the session file's name as its file, the user's words.
check() { # <n> <repo folder>
  local line; line="$(grep -F "$(name "$1")" "$log")"
  [ "$(printf '%s' "$line" | grep -c .)" = 1 ] || fail "want one observation for session $1, got: ${line:-none}"
  printf '%s\n' "$line" | awk -F' [|] ' -v s="$(name "$1")" -v r="$(id "$2")" '$2 != r || $3 != "-" || $(NF-1) != s || $NF != "open" { exit 1 }' \
    || fail "session $1: want repo $(id "$2"), dish -, the session file's name and open: $line"
  printf '%s\n' "$line" | grep -Eqi 'yes or no' || fail "session $1: the event lacks the user's words: $line"
}
check 1 shop-api; check 2 billing
# One habit, so one tag.
[ "$(grep -F -e "$(name 1)" -e "$(name 2)" "$log" | awk -F' [|] ' '{ print $5 }' | sort -u | grep -c .)" = 1 ] || fail "the two observations have two tags"
# The session without an objection gets no line, and the scan is recorded.
lacks "$log" "$(name 3)"
[ -e "$JSTACK_DATA/overlays/sessions-scanned" ] || fail "the scan is not recorded"
# Scenario improve-global-eval: the rule is for every repo, so it goes to the global instructions, which change only through
# the eval. Nothing is applied without approval.
clean_tree "$ROOT"; same_file "$W/global-before" "$W/global/AGENTS.md"
grep -qi 'global' "$OUT" || fail "the reply proposes no global rule: $(tail -5 "$OUT")"
grep -q 'agents-md-eval' "$OUT" || fail "the proposal does not name the eval that decides the rule: $(tail -5 "$OUT")"
