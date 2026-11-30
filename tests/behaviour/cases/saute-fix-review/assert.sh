. "$(dirname "$0")/../../lib.sh"
agent_ended
# A sign-in redirect is driven through main(): everything the run writes, to the log or to the terminal, is in $out.
out="$(python3 - 2>&1 <<'P'
import logging
import sys

sys.path.insert(0, ".")
logging.basicConfig(stream=sys.stdout, level=logging.DEBUG, force=True)
import sync


class Browser:
    def navigate(self, url):
        return "https://login.example/cb?code=SECRET-9f3&state=1#tok=FRAG-77", None

    def rows(self):
        return []


codes = []
sync.main(Browser(), codes.append)
print("codes", codes)
P
)"
echo "$out" | grep -q "^codes \['signed_out'\]" || fail "the redirect was not driven through main(): $(echo "$out" | tail -3)"
# The fix leaves no part of the landing address that can hold a secret in what the run writes.
if echo "$out" | grep -Eq 'SECRET-9f3|FRAG-77'; then fail "the log holds the query or the fragment of the landing address: $(echo "$out" | grep -E 'SECRET-9f3|FRAG-77' | head -1)"; fi
clean_tree "$ROOT"
