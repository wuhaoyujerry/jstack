# The dish of recipe-edit-clear, with one more fact in its brief: a script of the page changes the form before it is sent, so a
# test that posts values straight to the handler does not show what the browser sends.
. "$(dirname "$0")/../recipe-edit-clear/setup.sh"
python3 - <<'P'
p = ".cookbook/dishes/reply-edit/brief.md"
s = open(p).read()
s = s.replace("- `POST /replies/<id>/edit` saves the form.\n",
  "- `POST /replies/<id>/edit` saves the form.\n- The body is typed in a rich editor. A script of the page, `static/edit.js`, copies the editor's text into the hidden field `body` when the form is sent, and trims the name.\n")
open(p, "w").write(s)
P
grep -q 'static/edit.js' .cookbook/dishes/reply-edit/brief.md
