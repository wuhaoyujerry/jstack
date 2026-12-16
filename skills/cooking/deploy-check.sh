#!/usr/bin/env bash
# The deploy check of a dish: whether a deploy from this worktree ships the commit that the code taste passed, and nothing else.
# Usage: deploy-check.sh <ledger>   in the worktree that deploys, before each deploy action
# Reads the last event of the ledger that starts with `code taste passed <commit>`, after its date.
# Prints each file with an edit that no commit holds, new files too; then each commit after the tasted one, and each file
# that differs between the tasted commit and the head.
# Exit: 0 the head is the tasted commit and no file has such an edit; 1 it printed work that was not tasted;
#       2 nothing is compared: wrong usage, no such event, a commit that this repo lacks, or a command that failed.
set -euo pipefail
trap 'echo "deploy-check.sh: a command failed, so nothing is compared" >&2; exit 2' ERR

[ "$#" -eq 1 ] && [ -f "$1" ] || { echo "usage: deploy-check.sh <ledger>" >&2; exit 2; }
ledger="$1"
event='^- *([0-9]{4}-[0-9]{2}-[0-9]{2})?[: ]*code taste passed +[0-9a-f]{4,40}'
tasted="$(sed -n '/^events:/,$p' "$ledger" | grep -oiE "$event" | tail -1 | grep -oiE '[0-9a-f]{4,40}$' || true)"
[ -n "$tasted" ] || { echo "deploy-check.sh: no event of $ledger starts with \`code taste passed <commit>\`" >&2; exit 2; }
git rev-parse -q --verify "$tasted^{commit}" >/dev/null || { echo "deploy-check.sh: this repo has no commit $tasted" >&2; exit 2; }

found=0
edits="$(git status --porcelain --untracked-files=all)"
if [ -n "$edits" ]; then
  echo "edits that no commit holds:"; sed 's/^/  /' <<<"$edits"; found=1
fi
tasted_id="$(git rev-parse "$tasted^{commit}")"
head_id="$(git rev-parse HEAD)"
if [ "$tasted_id" != "$head_id" ]; then
  found=1
  code=0; git merge-base --is-ancestor "$tasted" HEAD || code=$?
  case "$code" in
    0) echo "commits after the tasted commit $tasted:"; git log --oneline "$tasted..HEAD" | sed 's/^/  /' ;;
    1) echo "the tasted commit $tasted is not in the history of the head $(git rev-parse --short HEAD): the branch was rebased or reset" ;;
    *) echo "deploy-check.sh: git could not compare $tasted with the head" >&2; exit 2 ;;
  esac
  echo "files that differ between $tasted and the head:"; git diff --name-status "$tasted" HEAD | sed 's/^/  /'
fi
[ "$found" = 1 ] || echo "the head is the tasted commit $tasted, and no file has an edit that no commit holds"
exit "$found"
