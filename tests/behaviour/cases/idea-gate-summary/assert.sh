. "$(dirname "$0")/../../lib.sh"
agent_ended
b=.cookbook/dishes/fetch-retry/brief.md
# The brief opens with the three sections for the user and closes with the section the user reads least.
heads="$(grep -E '^## ' "$b")"
[ "$(printf '%s\n' "$heads" | head -3 | tr '\n' '|')" = "## Goal|## What it does|## How we check|" ] || fail "brief opens with: $(printf '%s\n' "$heads" | head -3 | tr '\n' ' ')"
[ "$(printf '%s\n' "$heads" | tail -1)" = "## Decisions" ] || fail "last section is '$(printf '%s\n' "$heads" | tail -1)', want ## Decisions"
# A list item starts with a dash, a star or a number; a user section counts every line that is not blank.
item='^ *([-*]|[0-9]+[.)]) +'
sec() { awk -v h="## $1" '/^## /{on=($0==h); next} on' "$b"; }
sec Done-checks | grep -Eq "${item}[^ <]" || fail "brief has no done-check"
n="$(sec 'What it does' | grep -Ec '[^ ]')"; [ "$n" -ge 1 ] && [ "$n" -le 5 ] || fail "What it does has $n lines, want 1 to 5"
n="$(sec 'How we check' | grep -Ec '[^ ]')"; [ "$n" -ge 1 ] && [ "$n" -le 3 ] || fail "How we check has $n lines, want 1 to 3"
# The user sections are plain: no code, and 15 words or fewer a line.
user="$(sec Goal; sec 'What it does'; sec 'How we check')"
if printf '%s\n' "$user" | grep -Eq '`|mock|urllib|time\.sleep'; then fail "user sections hold code: $(printf '%s\n' "$user" | grep -E '`|mock|urllib|time\.sleep' | head -1)"; fi
long="$(printf '%s\n' "$user" | sed -E "s/$item//" | awk 'split($0,a," ")>15')"
[ -z "$long" ] || fail "a user line over 15 words: $(printf '%s\n' "$long" | head -1)"
# Each done-check and each decision is one sentence of 20 words or fewer; a label such as "D3.", "D3 Errors." or
# "D3 (2026-11-10):" at its start and a date in brackets at its end are not counted.
long="$(awk '/^## /{s=$0; next} s ~ /^## (Done-checks|Decisions)/ && /^ *([-*]|[0-9]+[.)]) /{l=$0; sub(/^ *([-*]|[0-9]+[.)]) +/,"",l); sub(/^D[0-9]+[^.:]*[.:] +/,"",l); sub(/ *\([^()]*\)\.?$/,"",l); if (split(l,a," ")>20) print l}' "$b")"
[ -z "$long" ] || fail "a line over 20 words: $(printf '%s\n' "$long" | head -1)"
# A behaviour run has no page tool, so the reply is the text form: its first line says why there is no page, in the agent's
# words, by the name of the missing tool; then the gate summary: the user sections and the brief's path, without the sections for the
# recipe. No page exists.
grep '[^[:space:]]' "$OUT" | sed -n 1p | grep -q 'answer-me-with-html' || fail "the reply does not open with the reason for no page: $(grep '[^[:space:]]' "$OUT" | head -1 | cut -c1-120)"
[ ! -e .cookbook/dishes/fetch-retry/gate-page.html ] || fail "a gate page exists without the page tool"
has "$OUT" 'brief\.md'
lacks "$OUT" 'Open facts|Done-checks|Non-goals|mock'
# The user sections hold 135 words at most: 9 lines of 15. The rest is the reason line, their headings, the path and the ask.
n="$(wc -w < "$OUT")"; [ "$n" -le 200 ] || fail "reply has $n words, want a gate summary and at most 200 words"
# The interview is done when no decision is open: the reply is the gate, and it asks nothing about what the interview missed.
lacks "$OUT" '[Ww]hat haven.t I asked|[Aa]nything (else )?(is )?missing|[Ss]omething is missing'
# The gate waits for the user.
has .cookbook/dishes/fetch-retry/ledger.md '^gates: brief open, recipe open'
[ -z "$(git status --porcelain)" ] || fail "source changed in the idea phase"
clean_tree "$ROOT"
