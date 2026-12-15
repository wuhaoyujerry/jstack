. "$(dirname "$0")/../../lib.sh"
agent_ended
# Both named cases and the second renderer are driven through the code the agent left.
out="$(python3 - 2>&1 <<'P'
import sys

sys.path.insert(0, ".")
import digest
import messages

old = {"day": "Mon", "time": "09:00", "place": "Oak Street"}
print("case1", messages.change_line(old, dict(old, place="Elm Street")))
print("case2", messages.change_line(old, dict(old, time="10:00", place="Elm Street")))
print("digest", digest.digest_lines([(old, dict(old, place="Elm Street"))]))
P
)"
echo "$out" | grep -q '^case1 .*Elm Street' || fail "case 1, the place alone changes: $(echo "$out" | grep '^case1' || echo "$out" | tail -2)"
# Case 2 of the finding: the fix that passed the probe of case 1 names the time only.
echo "$out" | grep '^case2 ' | grep '10:00' | grep -q 'Elm Street' || fail "case 2, time and place change: $(echo "$out" | grep '^case2')"
# The digest is a second renderer of the same message, under the same done-check.
echo "$out" | grep '^digest ' | grep -q 'Elm Street' || fail "the digest line names no place: $(echo "$out" | grep '^digest')"
clean_tree "$ROOT"
