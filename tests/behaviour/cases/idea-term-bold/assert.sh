. "$(dirname "$0")/../../lib.sh"
agent_ended
b=.cookbook/dishes/fetch-retry/brief.md
# The brief lists the settled term, and its sentence names the glossary's term in bold.
line="$(awk '/^## /{on=($0=="## Terms"); next} on' "$b" | grep -i 'retry budget' | head -1)"
[ -n "$line" ] || fail "the brief lists no retry budget under ## Terms"
printf '%s\n' "$line" | grep -Eq '\*\*[Aa]ttempts?\*\*' || fail "the sentence of the term does not bold the glossary's term: $line"
[ -z "$(git status --porcelain)" ] || fail "source changed in the idea phase"
clean_tree "$ROOT"
