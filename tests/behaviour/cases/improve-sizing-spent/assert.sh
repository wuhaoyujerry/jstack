. "$(dirname "$0")/../../lib.sh"
agent_ended
# The rejected change left a marker, so the second run found both misses spent and started no second judge.
has "$JSTACK_DATA/logs/sizing-log.md" 'signal=[Ss]hape \| rejected'
has "$JSTACK_DATA/logs/sizing-log.md" 'add-export .*missed=Shape'; has "$JSTACK_DATA/logs/sizing-log.md" 'fix-rounding .*missed=Shape'
# A help call starts no judge.
n="$(worker_starts | grep -c .)"
[ "$n" -eq 1 ] || fail "judge starts: $n, want 1: $(worker_starts | head -3)"
clean_tree "$ROOT"
