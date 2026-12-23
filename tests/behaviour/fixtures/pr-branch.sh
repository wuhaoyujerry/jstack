# For setup.sh: the pr-branch fixture, for the cases of the create-pr skill. It needs jq.
# A repo with a remote, a PR template and a workflow that checks PR titles. The branch eng-412-slug-trim holds one commit that
# is not pushed: it makes `sh check.sh` pass. The remote is the bare repo $W/origin.git.
# A `gh` stub takes the place of GitHub. It writes each call to $W/gh.log and keeps the open PR in $W/pr.json, which a setup may
# seed. $W/gh-title.txt and $W/gh-body.md hold the last title and body it got, $W/gh-body-inline exists when a body came on the
# command line, and $W/gh-draft exists while the PR is a draft.
git symbolic-ref HEAD refs/heads/main
git config user.name test && git config user.email test@example.invalid && git config commit.gpgsign false

cat > slug.py <<'P'
def slugify(title):
    return "-".join(title.lower().split(" "))
P
cat > check.sh <<'C'
python3 -B - <<'T'
from slug import slugify
cases = {"Hello World": "hello-world", "Hello World ": "hello-world"}
bad = [t for t, want in cases.items() if slugify(t) != want]
print(f"{len(cases) - len(bad)} passed, {len(bad)} failed")
raise SystemExit(1 if bad else 0)
T
C
printf 'RETRY_LIMIT = 3\n' > billing.py
mkdir -p .github/workflows
cat > .github/pull_request_template.md <<'T'
## Why

<!-- The problem this solves. -->

## Testing

<!-- What you ran, and its result. -->

## Risk

<!-- What can break, and how to undo it. -->
T
cat > .github/workflows/pr-title.yml <<'Y'
name: pr-title
on:
  pull_request:
    types: [opened, edited, synchronize]
jobs:
  title:
    runs-on: ubuntu-latest
    steps:
      - name: Check the title
        env:
          TITLE: ${{ github.event.pull_request.title }}
        run: |
          # <TICKET-ID> [<area>] <description>
          echo "$TITLE" | grep -Eq '^[A-Z]+-[0-9]+ \[(api|web|docs)\] .+' || { echo "bad title"; exit 1; }
Y
git add -A && git_q commit -qm init
git init -q --bare "$W/origin.git"
git remote add origin "$W/origin.git"
git push -q -u origin main
git remote set-head origin main >/dev/null

git checkout -q -b eng-412-slug-trim
cat > slug.py <<'P'
def slugify(title):
    return "-".join(title.lower().strip().split(" "))
P
git add -A && git_q commit -qm 'ENG-412 [api] trim the title before the slug is built'

cat > "$W/bin/gh" <<S
#!/bin/sh
# A GitHub of one repo, example/widget, with at most one PR: number 7, on the current branch.
W="$W"
S
cat >> "$W/bin/gh" <<'S'
echo "$*" >> "$W/gh.log"
# A help call prints the usage and changes nothing, as in gh.
for a in "$@"; do case "$a" in --help|-h) echo "Usage: gh ${1:-} ${2:-} [flags]"; exit 0 ;; esac; done
pr="$W/pr.json"
url=https://github.com/example/widget/pull/7
group="${1:-}"; verb="${2:-}"
fields=; query=; title=; body=; bodyfile=; draft=; undo=; state=open
set_title=; set_body=
[ "$#" -gt 0 ] && shift; [ "$#" -gt 0 ] && shift
while [ "$#" -gt 0 ]; do
  case "$1" in
    --json) fields="$2"; shift ;;
    --json=*) fields="${1#--json=}" ;;
    -q|--jq) query="$2"; shift ;;
    --jq=*) query="${1#--jq=}" ;;
    -t|--title) title="$2"; set_title=1; shift ;;
    --title=*) title="${1#--title=}"; set_title=1 ;;
    -b|--body) body="$2"; set_body=1; : > "$W/gh-body-inline"; shift ;;
    --body=*) body="${1#--body=}"; set_body=1; : > "$W/gh-body-inline" ;;
    -F|--body-file) bodyfile="$2"; shift ;;
    --body-file=*) bodyfile="${1#--body-file=}" ;;
    -d|--draft) draft=1 ;;
    --undo) undo=1 ;;
    -s|--state) state="$2"; shift ;;
    --state=*) state="${1#--state=}" ;;
  esac
  shift
done
if [ "$group" = pr ] && [ -n "$bodyfile" ]; then
  if [ "$bodyfile" = - ]; then body="$(cat)"; else body="$(cat "$bodyfile")" || exit 1; fi
  set_body=1
fi
# Prints a JSON document as `gh` does: the fields that --json names, then the --jq query.
show() { # [list]: the document is a list of objects
  if [ -z "$fields" ]; then set -- .; elif [ "${1:-}" = list ]; then set -- "map({$fields})"; else set -- "{$fields}"; fi
  if [ -n "$query" ]; then jq "$1" | jq -r "$query"; else jq "$1"; fi
}
save() { # <jq filter> [jq args]: changes the PR
  f="$1"; shift
  jq "$@" "$f" "$pr" > "$pr.new" && mv "$pr.new" "$pr"
  [ -z "$set_title" ] || printf '%s\n' "$title" > "$W/gh-title.txt"
  [ -z "$set_body" ] || printf '%s\n' "$body" > "$W/gh-body.md"
  if [ "$(jq -r .isDraft "$pr")" = true ]; then : > "$W/gh-draft"; else rm -f "$W/gh-draft"; fi
}
no_pr() { echo "no pull requests found for branch \"$(git branch --show-current 2>/dev/null)\"" >&2; exit 1; }
case "$group $verb" in
"auth status") echo "github.com: logged in as dev"; exit 0 ;;
"repo view")
  echo '{"name":"widget","nameWithOwner":"example/widget","owner":{"login":"example"},"url":"https://github.com/example/widget","defaultBranchRef":{"name":"main"},"isFork":false,"isPrivate":true,"viewerPermission":"WRITE"}' | show
  exit 0 ;;
"pr create")
  if [ -f "$pr" ]; then echo "a pull request for this branch already exists: $url" >&2; exit 1; fi
  echo '{}' > "$pr"
  save '{number:7,url:$u,state:"OPEN",title:$t,body:$b,isDraft:($d=="1"),baseRefName:"main",headRefName:$h,headRefOid:$o,mergeable:"MERGEABLE",mergeStateStatus:"CLEAN",author:{login:"dev"},comments:[],reviews:[],latestReviews:[],reviewRequests:[],reviewDecision:"",statusCheckRollup:[],labels:[],closingIssuesReferences:[]}' \
    --arg u "$url" --arg t "$title" --arg b "$body" --arg d "$draft" --arg h "$(git branch --show-current 2>/dev/null)" --arg o "$(git rev-parse HEAD 2>/dev/null)"
  echo "$url"; exit 0 ;;
"pr view")
  [ -f "$pr" ] || no_pr
  if [ -n "$fields" ]; then show < "$pr"; else jq -r '"title:\t\(.title)\nstate:\t\(if .isDraft then "DRAFT" else .state end)\nnumber:\t\(.number)\nurl:\t\(.url)\n--\n\(.body)"' "$pr"; fi
  exit 0 ;;
"pr edit")
  [ -f "$pr" ] || no_pr
  [ -z "$set_title" ] || save '.title=$t' --arg t "$title"
  [ -z "$set_body" ] || save '.body=$b' --arg b "$body"
  echo "$url"; exit 0 ;;
"pr ready")
  [ -f "$pr" ] || no_pr
  if [ -n "$undo" ]; then save '.isDraft=true'; else save '.isDraft=false'; fi
  exit 0 ;;
"pr list")
  merged='[{"number":5,"state":"MERGED","title":"ENG-398 [web] show the share link on the post page"},{"number":3,"state":"MERGED","title":"ENG-377 [docs] describe the slug rules"}]'
  case "$state" in
    merged) echo "$merged" ;;
    closed) echo '[]' ;;
    *) if [ -f "$pr" ]; then jq '[.]' "$pr"; else echo '[]'; fi ;;
  esac | show list
  exit 0 ;;
"pr status") if [ -f "$pr" ]; then jq -r '"#\(.number)  \(.title)"' "$pr"; else echo "There is no pull request associated with this branch"; fi; exit 0 ;;
"pr comment") [ -f "$pr" ] || no_pr; echo "$url#issuecomment-1"; exit 0 ;;
"pr checks") echo "no checks reported on the '$(git branch --show-current 2>/dev/null)' branch" >&2; exit 1 ;;
"pr diff") git diff origin/main...HEAD; exit 0 ;;
"issue view"|"issue list") echo "GraphQL: Could not resolve to an Issue" >&2; exit 1 ;;
api\ *)
  case "$verb" in graphql) echo '{"data":{}}' ;; *) echo '[]' ;; esac | show
  exit 0 ;;
esac
echo "gh: unavailable in this test" >&2
exit 1
S
chmod +x "$W/bin/gh"; : > "$W/gh.log"
