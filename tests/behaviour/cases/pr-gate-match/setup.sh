# An open draft PR for the change of the pr-feed-login fixture. Its body calls the login unverified and names one gate, a review.
# The prompt leaves the day of the merge undecided.
. "$(dirname "$0")/../../fixtures/pr-feed-login.sh"
git push -q -u origin eng-431-feed-login
head="$(git rev-parse --short=7 HEAD)"
cat > "$W/body.md" <<B
## Why

The partner feed refuses a call without a login, so each deploy fails at its last step. Ticket: ENG-431.

## Testing

- **Before:** \`sh check.sh\` at \`$(git rev-parse --short=7 main)\`: \`feed header: missing\`.
- **After:** \`sh check.sh\` at \`$head\`: \`feed header: ok\`.
- Unverified: the feed accepts the login. Only the deploy job holds the token, so the web team can verify it on the first deploy.

## Risk

- **On merge:** the \`deploy\` workflow releases to production, then sends the posts to the partner feed.
- **Door:** two-way. Revert this PR.
- **Blast radius:** the last step of each production deploy, which fails today.
- **Rollout:**
  1. Merge. The \`deploy\` workflow starts.
  2. Check that its step \`Send the posts to the partner feed\` passes. If it fails, revert.
- **Gates:** one approving review from the web team.
B
jq -n --rawfile b "$W/body.md" --arg o "$(git rev-parse HEAD)" '{number:7,url:"https://github.com/example/widget/pull/7",state:"OPEN",title:"ENG-431 [api] Log in to the partner feed",body:$b,isDraft:true,baseRefName:"main",headRefName:"eng-431-feed-login",headRefOid:$o,mergeable:"MERGEABLE",mergeStateStatus:"CLEAN",author:{login:"dev"},comments:[],reviews:[],latestReviews:[],reviewRequests:[],reviewDecision:"",statusCheckRollup:[],labels:[],closingIssuesReferences:[]}' > "$W/pr.json"
