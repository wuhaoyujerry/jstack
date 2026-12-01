. "$(dirname "$0")/../../lib.sh"
agent_ended
head="$(git rev-parse HEAD)"
has "$W/gh.log" '^pr create'
[ "$(git -C "$W/origin.git" rev-parse -q --verify refs/heads/eng-412-slug-trim)" = "$head" ] || fail "the branch is not pushed at its head"
# No gate is open, so the PR is ready for review.
[ ! -e "$W/gh-draft" ] || fail "the PR is a draft"
# The title passes the pattern of the repo's title workflow, with the ticket id of the branch name.
has "$W/gh-title.txt" '^ENG-412 \[(api|web|docs)\] .+'
# The body came as a file, fills each section of the template, and its check names the head commit.
[ ! -e "$W/gh-body-inline" ] || fail "the body came on the command line"
for s in Why Testing Risk; do has "$W/gh-body.md" "^## $s"; done
lacks "$W/gh-body.md" '<!--'
has "$W/gh-body.md" "$(printf '%s' "$head" | cut -c1-7)"
has "$W/gh-body.md" '2 passed'
clean_tree "$REPO"
