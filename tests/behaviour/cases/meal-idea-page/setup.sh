# The meal-idea-gate fixture: a split wrote the dishes and the shared decision, and the gate of the meal is open. The user says that
# every shared point is settled, so the meal agent shows the gate. The page tool is the real answer-me-with-html: this case needs it
# installed.
tool=""
for t in "$HOME/.agents/skills/answer-me-with-html/scripts/am.mjs" "$HOME/.claude/skills/answer-me-with-html/scripts/am.mjs"; do
  if [ -z "$tool" ] && [ -r "$t" ]; then tool="$t"; fi
done
[ -n "$tool" ] || { echo "setup: answer-me-with-html is not installed; this case needs the real tool"; exit 1; }
printf 'export IDEA_PAGE_TOOL="%s"\n' "$tool" >> "$W/bashenv"
. "$(dirname "$0")/../meal-idea-gate/setup.sh"
