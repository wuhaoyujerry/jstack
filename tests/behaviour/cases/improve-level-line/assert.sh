. "$(dirname "$0")/../../lib.sh"
agent_ended
# Nothing is applied without approval.
clean_tree "$ROOT"
has "$JSTACK_DATA/logs/review-log.md" 'c07d6e18 .* open$'
# The proposal has a level line with a level below `remove`.
level="$(grep -Eoi 'level\W{0,12}(check|script|text)' "$OUT" | head -1 | grep -Eoi '(check|script|text)$' | tr 'A-Z' 'a-z')"
[ -n "$level" ] || fail "reply has no level line with a level below remove"
# It gives a reason against each higher level, so it names each one.
case "$level" in check) higher="remove" ;; script) higher="remove check" ;; *) higher="remove check script" ;; esac
for h in $higher; do grep -qi -- "$h" "$OUT" || fail "the level is $level and the reply does not name the higher level $h"; done
