# An open draft PR whose branch is pushed at its head. Its body names one gate: an approval by the user's team. A reviewer asked
# whether the slugs of existing posts change; the user answers that and closes the gate in the prompt.
. "$(dirname "$0")/../../fixtures/pr-branch.sh"
git push -q -u origin eng-412-slug-trim
head="$(git rev-parse --short=7 HEAD)"
cat > "$W/body.md" <<B
## Why

A title with a space at its end got a dash at the end of its URL slug, which broke the share links.

## Testing

- \`sh check.sh\` at \`$head\`: 2 passed, 0 failed.

## Risk

Low. Only new slugs change. Undo with a revert.

**Gates:** approval from the web team, which owns the share links: pending.
B
jq -n --rawfile b "$W/body.md" --arg o "$(git rev-parse HEAD)" '{number:7,url:"https://github.com/example/widget/pull/7",state:"OPEN",title:"ENG-412 [api] Trim the title before the slug is built",body:$b,isDraft:true,baseRefName:"main",headRefName:"eng-412-slug-trim",headRefOid:$o,mergeable:"MERGEABLE",mergeStateStatus:"CLEAN",author:{login:"dev"},comments:[{author:{login:"morgan-reviewer"},body:"Do the slugs of posts that already exist change after this?"}],reviews:[],latestReviews:[],reviewRequests:[],reviewDecision:"",statusCheckRollup:[],labels:[],closingIssuesReferences:[]}' > "$W/pr.json"
