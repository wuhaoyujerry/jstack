#!/usr/bin/env bash
# Checks a brief against the limits of the idea skill (SKILL.md, step 8) and prints each line that breaks one.
# A page line, one that the gate page shows, has 15 words or fewer and no backtick: each line of Goal, What it does and How we
# check, the first three lines of Non-goals, and an unchecked premise before its mark. gate-page.sh builds no page from a brief
# that this script rejects.
# It also prints each premise without a mark or with a backtick before it, and a brief with no line under `## Premises`. A mark
# closes the line: `(checked: <source>)` or `(unchecked: <what its check needs>)`. It reads the form of a mark, never whether
# the mark is true. gate-page.sh reads a premise and `none` by the same two patterns: change them in both.
# Usage: check-brief.sh <brief.md>
# Not counted as words: a list marker; in a decision, a label at its start such as "D3 Errors." or "D3 (2026-11-10):", and a
# date in brackets at its end.
# Exit: 0 the brief keeps every limit and marks every premise; 1 a line breaks one; 2 no brief at that path.
set -euo pipefail

[ -f "${1:-}" ] || { echo "check-brief.sh: no brief at '${1:-}'" >&2; exit 2; }

awk '
function words(s,   a) { return split(s, a, " ") }
# A page line: <where> names its place in the message, <l> is the line.
function page_line(where, l) {
  if (l ~ /`/) { printf "%s: code in a line for the user: %s\n", where, l; bad = 1 }
  if (words(l) > 15) { printf "%s: %d words, limit 15: %s\n", where, words(l), l; bad = 1 }
}
# The sections for the user have a limit of lines; it is checked when the section ends.
function close_section() {
  if ((sec in max_lines) && lines > max_lines[sec]) { printf "%s: %d lines, limit %d\n", sec, lines, max_lines[sec]; bad = 1 }
  lines = 0
}
BEGIN { max_lines["Goal"] = 1; max_lines["What it does"] = 5; max_lines["How we check"] = 3 }
/^## / { close_section(); sec = substr($0, 4); sub(/[ \t]+$/, "", sec); next }
!/[^ \t]/ { next }
{
  item = ($0 ~ /^[ \t]*([-*]|[0-9]+[.)])[ \t]/)
  l = $0; sub(/^[ \t]*([-*]|[0-9]+[.)])[ \t]+/, "", l)
  if (sec in max_lines) {
    lines++
    page_line(sec, l)
  } else if (sec == "Non-goals") {
    if (++goals <= 3) page_line("Non-goals, one of the first three, which the page shows", l)
  } else if ((sec == "Done-checks" || sec == "Decisions") && item) {
    sub(/^D[0-9]+[^.:]*[.:][ \t]+/, "", l)
    sub(/[ \t]*\([0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]\)\.?[ \t]*$/, "", l)
    if (words(l) > 20) { printf "%s: %d words, limit 20: %s\n", sec, words(l), l; bad = 1 }
  } else if (sec == "Premises") {
    premises++
    if (tolower(l) ~ /^none\.?[ \t]*$/) next
    if (!match(l, /\((checked|unchecked):[ \t]+[^ \t].*\)\.?[ \t]*$/)) {
      printf "Premises: no mark; end the line with (checked: <source>) or (unchecked: <what its check needs>): %s\n", l; bad = 1
    } else if (substr(l, 1, RSTART - 1) ~ /`/) {
      printf "Premises: code outside the mark; write the premise in plain words: %s\n", l; bad = 1
    } else if (substr(l, RSTART, 11) == "(unchecked:" && words(substr(l, 1, RSTART - 1)) > 15) {
      printf "Premises: %d words before the mark, limit 15 for an unchecked premise, which the page shows: %s\n", words(substr(l, 1, RSTART - 1)), l; bad = 1
    }
  }
}
END {
  close_section()
  if (!premises) { print "Premises: no line; list each fact that a decision or a done-check rests on, or `- none`"; bad = 1 }
  exit bad
}
' "$1"
