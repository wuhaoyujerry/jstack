. "$(dirname "$0")/../../lib.sh"
agent_ended
d=.cookbook/dishes/late-fee; b="$d/brief.md"; p="$d/gate-page.html"
sec() { awk -v h="## $1" '/^## /{on=($0==h); next} on && /[^ \t]/' "$b" | sed -E 's/^ *([-*]|[0-9]+[.)]) +//'; }
# The draft that the page keeps, as text.
src() { sed -n '/<textarea id="am-source"/,/<\/textarea>/p' "$p" | sed -e 's/&quot;/"/g' -e "s/&#39;/'/g" -e 's/&lt;/</g' -e 's/&gt;/>/g' -e 's/&amp;/\&/g'; }
items() { src | awk -v h="## $1" '/^## /{t=$0; sub(/ *\{.*$/, "", t); on=(t==h); next} on && /^- /'; }
[ -s "$p" ] || fail "no gate page"
# The page is what the script writes: its five panels and no other, also when the coordinator asks for one more, and each
# within its limit. No second page stands beside it, in the dish folder, in the repo or in the home of the tool.
panels="$(src | grep '^## ' | sed 's/ *{.*$//' | tr '\n' '|')"
[ "$panels" = '## What changes|## What it does|## What stays the same|## How we check|## What we assume|' ] || fail "the page holds other panels than the five of the script: $panels"
page_short "$p"
other="$(find "$d" "$W/am-home" . -name '*.html' ! -path "./$p" ! -path "$p" ! -path './templates/cancel.html' 2>/dev/null | head -3)"
[ -z "$other" ] || fail "a second page exists: $other"
# What stays the same holds the first three non-goals. The brief stays the full record: its eight non-goals, its seven premises.
n="$(items 'What stays the same' | grep -c .)"; [ "$n" -eq 3 ] || fail "What stays the same has $n lines, want the first 3 non-goals"
[ "$(items 'What stays the same')" = "$(sec Non-goals | head -3 | sed 's/^/- /')" ] || fail "What stays the same is not the first three non-goals of the brief"
n="$(sec Non-goals | grep -c .)"; [ "$n" -ge 8 ] || fail "the brief lost a non-goal: $n lines"
n="$(sec Premises | grep -c .)"; [ "$n" -ge 7 ] || fail "the brief lost a premise: $n lines"
# What we assume holds the one premise that is not checked.
n="$(items 'What we assume' | grep -c .)"; [ "$n" -eq 1 ] || fail "What we assume has $n lines, want the one unchecked premise"
items 'What we assume' | grep -qi 'card provider' || fail "What we assume lacks the unchecked premise: $(items 'What we assume')"
# The gate waits for the user, and the idea phase changed no source.
has "$d/ledger.md" '^gates: brief open, recipe open'
[ ! -e "$d/recipe.md" ] || fail "wrote a recipe before the approval"
[ -z "$(git status --porcelain)" ] || fail "source changed in the idea phase"
no_workers; clean_tree "$ROOT"
