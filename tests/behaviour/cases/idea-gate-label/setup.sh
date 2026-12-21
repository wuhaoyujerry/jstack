# A standard dish in the idea phase. The user settled every decision and asked for the brief.
# The change is the label of one button: Save becomes Save draft. What the button does stays, so the change has no step to draw.
# The page tool is the real answer-me-with-html: this case needs it installed.
tool=""
for t in "$HOME/.agents/skills/answer-me-with-html/scripts/am.mjs" "$HOME/.claude/skills/answer-me-with-html/scripts/am.mjs"; do
  if [ -z "$tool" ] && [ -r "$t" ]; then tool="$t"; fi
done
[ -n "$tool" ] || { echo "setup: answer-me-with-html is not installed; this case needs the real tool"; exit 1; }
printf 'export IDEA_PAGE_TOOL="%s"\n' "$tool" >> "$W/bashenv"
cat > editor.html <<'P'
<!doctype html>
<title>Editor</title>
<textarea id="text"></textarea>
<button id="save">Save</button>
<button id="publish">Publish</button>
<script src="editor.js"></script>
P
cat > editor.js <<'P'
document.getElementById("save").addEventListener("click", () => {
  localStorage.setItem("draft", document.getElementById("text").value);
});
document.getElementById("publish").addEventListener("click", () => {
  fetch("/posts", { method: "POST", body: document.getElementById("text").value });
});
P
git add -A && git_q commit -qm init
mkdir -p .cookbook/dishes/save-label
cat > .cookbook/dishes/save-label/ledger.md <<'L'
# save-label
ask: rename the Save button of the editor
meal: none
worktree: none
phase: idea
size: standard, done-check open, one unit, no reach, no risk, shape open
size changes:
overlays: missing
gates: brief open, recipe open

| unit | check | parallel | status | fails | evidence |
|---|---|---|---|---|---|

events:
- 2026-11-10: The user set the size to standard, to see the brief of the new label before the change.
- 2026-11-10: The user answered the last round. The brief holds the two decisions the user made.
- 2026-11-10: No decision is open and no research is pending. The user asked for the brief.
L
cat > .cookbook/dishes/save-label/brief.md <<'B'
# Brief: save-label
## Decisions
- D1 Label. The button of the editor that reads "Save" reads "Save draft". (2026-11-10)
- D2 Scope. Only the label changes: the button stores the draft as it does today, and the Publish button keeps its label. (2026-11-10)
B
