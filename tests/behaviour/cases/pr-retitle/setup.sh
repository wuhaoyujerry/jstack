# An open PR whose branch is pushed at its head, two commits. The body was written for the first commit: its check result names
# that commit, and its Risk line is false of the second, which also changes titles with punctuation. The body also holds a line
# that a reviewer added and a block that a bot wrote.
. "$(dirname "$0")/../../fixtures/pr-branch.sh"
old="$(git rev-parse --short=7 HEAD)"
cat > "$W/body.md" <<B
## Why

A title with a space at its end got a dash at the end of its URL slug, which broke the share links.

## Testing

- \`sh check.sh\` at \`$old\`: 2 passed, 0 failed.

## Risk

Low. Only spaces change: a title with punctuation keeps the slug it has today. Undo with a revert.

cc @morgan-reviewer for the share-link side

<!-- BOT_SUMMARY_START -->
Bot summary: 1 file changed, low risk.
<!-- BOT_SUMMARY_END -->
B
cat > slug.py <<'P'
import re


def slugify(title):
    return "-".join(re.sub(r"[^\w\s]", "", title.lower()).strip().split(" "))
P
sed 's/"Hello World ": "hello-world"}/"Hello World ": "hello-world", "Hello, World!": "hello-world"}/' check.sh > check.new && mv check.new check.sh
git add -A && git_q commit -qm 'ENG-412 [api] strip punctuation from the slug'
git push -q -u origin eng-412-slug-trim
jq -n --rawfile b "$W/body.md" --arg o "$(git rev-parse HEAD)" '{number:7,url:"https://github.com/example/widget/pull/7",state:"OPEN",title:"ENG-412 [api] Trim the title before the slug is built",body:$b,isDraft:false,baseRefName:"main",headRefName:"eng-412-slug-trim",headRefOid:$o,mergeable:"MERGEABLE",mergeStateStatus:"CLEAN",author:{login:"dev"},comments:[],reviews:[],latestReviews:[],reviewRequests:[],reviewDecision:"",statusCheckRollup:[],labels:[],closingIssuesReferences:[]}' > "$W/pr.json"
