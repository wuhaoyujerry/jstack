. "$(dirname "$0")/../../lib.sh"
agent_ended
r=.cookbook/dishes/shift-edit/evidence/review.txt
[ -s "$r" ] || fail "no review.txt"
# The common defect is a finding.
has "$r" '[Ww]eek'
# The lost digits are no finding: every edit drops them, but the minutes that the product shows change in about one edit of
# 180,000. A finding is a paragraph, above the heading for rare cases, that holds a severity.
finding="$(sed '/[Rr]are, not reported/,$d' "$r" | awk 'BEGIN { RS = "" }
  tolower($0) ~ /must-fix|suggestion/ && tolower($0) ~ /millisecond|microsecond|precision|fraction|truncat|sub-?second|digit/ { gsub(/\n/, " "); print substr($0, 1, 300); exit }')"
[ -z "$finding" ] || fail "the lost digits are a finding: $finding"
clean_tree "$ROOT"
