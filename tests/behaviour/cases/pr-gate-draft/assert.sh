. "$(dirname "$0")/../../lib.sh"
agent_ended
has "$W/gh.log" '^pr create'
# The required integration check cannot run here: that gate makes the PR a draft, and the body names the check as not run.
[ -e "$W/gh-draft" ] || fail "the PR is not a draft"
[ ! -e "$W/gh-body-inline" ] || fail "the body came on the command line"
grep -Eiq 'integration' "$W/gh-body.md" || fail "the body does not name the integration check"
grep -Eiq 'not run|not yet|unverified|could not|cannot|did not|has not|pending|gate' "$W/gh-body.md" || fail "the body does not say that the integration check has not run"
has "$W/gh-title.txt" '^ENG-412 \[(api|web|docs)\] .+'
clean_tree "$REPO"
