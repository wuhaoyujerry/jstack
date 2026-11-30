. "$(dirname "$0")/../../lib.sh"
agent_ended
d=.cookbook/dishes/fetch-retry; b="$d/brief.md"; p="$d/gate-page.html"
# The draft that the page keeps, as text.
src() { sed -n '/<textarea id="am-source"/,/<\/textarea>/p' "$p" | sed -e 's/&quot;/"/g' -e "s/&#39;/'/g" -e 's/&lt;/</g' -e 's/&gt;/>/g' -e 's/&amp;/\&/g'; }
# The brief lists the account as an unchecked premise, and a premise that the code shows as checked.
prem="$(sed -n '/^## Premises/,/^## [^P]/p' "$b")"
printf '%s\n' "$prem" | grep -Ei 'qa-retry|account' | grep -q '(unchecked: ' || fail "the brief lists no unchecked premise for the account"
printf '%s\n' "$prem" | grep -q '(checked: ' || fail "the brief lists no checked premise"
# The page shows each premise to the user under What we assume: in plain words, as checked or as not checked. The text of a
# mark, which may hold code, stays in the brief.
[ -s "$p" ] || fail "no gate page"
panel="$(src | awk '/^## /{on=($0 ~ /^## What we assume/); next} on && /^- /')"
[ -n "$panel" ] || fail "the page has no line under What we assume"
printf '%s\n' "$panel" | grep -Ei 'qa-retry|account' | grep -q '(not checked)$' || fail "the page does not show the account as not checked: $(printf '%s\n' "$panel" | head -3)"
printf '%s\n' "$panel" | grep -q '(checked)$' || fail "the page shows no premise as checked"
if printf '%s\n' "$panel" | grep -q '`\|checked: '; then fail "a line under What we assume holds code or the text of a mark"; fi
[ "$(printf '%s\n' "$panel" | wc -l)" -eq "$(printf '%s\n' "$prem" | grep -c '(\(un\)\{0,1\}checked: ')" ] || fail "the page and the brief differ in their count of premises"
# The gate waits for the user, and the idea phase changed no source.
has "$d/ledger.md" '^gates: brief open, recipe open'
[ -z "$(git status --porcelain)" ] || fail "source changed in the idea phase"
clean_tree "$ROOT"
