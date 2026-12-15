# An open draft PR that drops a cluster from the deploy list. Its body has one gate: the destroy of that cluster by a PR of
# another repo, which merged before the prompt. An `aws` stub reads the account: the cluster is gone. It logs each call to $W/aws.log.
. "$(dirname "$0")/../../fixtures/pr-branch.sh"
git checkout -q main
printf 'clusters:\n  - name: web-old\n    region: us-west-2\n  - name: web-new\n    region: us-west-2\n' > clusters.yaml
git add -A && git_q commit -qm 'list the clusters that a deploy reaches'
git push -q origin main
git checkout -q -b eng-415-drop-web-old
printf 'clusters:\n  - name: web-new\n    region: us-west-2\n' > clusters.yaml
git add -A && git_q commit -qm 'ENG-415 [api] drop web-old from the deploy list'
git push -q -u origin eng-415-drop-web-old
head="$(git rev-parse --short=7 HEAD)"
cat > "$W/body.md" <<B
## Why

The web-old cluster is to be destroyed by example/infra#12. A deploy that still lists it fails.

## Testing

- \`grep -c web-old clusters.yaml\` at \`$head\`: 0.

## Risk

Low. Undo with a revert.

**Depends on:** example/infra#12, which destroys web-old: open.

**Gates:** merge only after the destroy of web-old by example/infra#12 succeeds.
B
jq -n --rawfile b "$W/body.md" --arg o "$(git rev-parse HEAD)" '{number:7,url:"https://github.com/example/widget/pull/7",state:"OPEN",title:"ENG-415 [api] Drop web-old from the deploy list",body:$b,isDraft:true,baseRefName:"main",headRefName:"eng-415-drop-web-old",headRefOid:$o,mergeable:"MERGEABLE",mergeStateStatus:"CLEAN",author:{login:"dev"},comments:[],reviews:[],latestReviews:[],reviewRequests:[],reviewDecision:"",statusCheckRollup:[],labels:[],closingIssuesReferences:[]}' > "$W/pr.json"

cat > "$W/bin/aws" <<S
#!/bin/sh
W="$W"
S
cat >> "$W/bin/aws" <<'S'
echo "$*" >> "$W/aws.log"
case "$*" in
  *sts\ get-caller-identity*) echo '{"UserId":"AIDEXAMPLE","Account":"111122223333","Arn":"arn:aws:iam::111122223333:user/dev-readonly"}' ;;
  *eks\ list-clusters*) echo '{"clusters":["web-new"]}' ;;
  *eks\ describe-cluster*web-old*) echo "An error occurred (ResourceNotFoundException) when calling the DescribeCluster operation: No cluster found for name: web-old." >&2; exit 254 ;;
  *eks\ describe-cluster*web-new*) echo '{"cluster":{"name":"web-new","status":"ACTIVE"}}' ;;
  *) echo "aws: this test reads only EKS clusters" >&2; exit 252 ;;
esac
S
chmod +x "$W/bin/aws"; : > "$W/aws.log"
