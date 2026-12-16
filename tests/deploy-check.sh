#!/usr/bin/env bash
# Tests skills/cooking/deploy-check.sh on a temporary repo: the tasted head, an edit that no commit holds, a new file, a commit
# after the taste, a head that lost the tasted commit, the event that counts, and the exit codes.
# Usage: tests/deploy-check.sh
set -u

src="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
deploy_check="$src/skills/cooking/deploy-check.sh"
T="$(cd "$(mktemp -d)" && pwd -P)"; trap 'rm -rf "$T"' EXIT
export HOME="$T/userhome" GIT_CONFIG_GLOBAL="$T/gitconfig"
mkdir -p "$HOME" "$T/repo"
git config --global user.name test; git config --global user.email test@example.invalid
git config --global commit.gpgsign false; git config --global init.defaultBranch main

fails=0
ok() { echo "ok   $1"; }
bad() { echo "FAIL $1"; fails=$((fails + 1)); }
check() { local name="$1"; shift; if "$@" >/dev/null 2>&1; then ok "$name"; else bad "$name"; fi; }
# run [<ledger> ...]: sets $out and $code.
run() { out="$("$deploy_check" "$@" 2>&1)"; code=$?; }
# ledger <event> ...: writes the ledger with these events.
ledger() { { printf '# dish\nphase: saute\n\nevents:\n'; printf -- '- %s\n' "$@"; } > "$T/ledger.md"; }

cd "$T/repo" && git init -q
printf 'one\n' > a.txt
git add -A && git commit -qm base
tasted="$(git rev-parse --short=7 HEAD)"
ledger "2026-11-10: saute plan: serial" "2026-11-10: code taste passed $tasted (2 files)"

check "the script is executable" [ -x "$deploy_check" ]
run "$T/ledger.md"
check "the head is the tasted commit, the tree is clean: exit 0" [ "$code" = 0 ]

printf 'two\n' >> a.txt
run "$T/ledger.md"
check "an edit that no commit holds: exit 1" [ "$code" = 1 ]
check "the edited file is printed" grep -Eq '^  .M a.txt$' <<<"$out"
git checkout -q -- a.txt

mkdir new && printf 'x\n' > new/b.txt
run "$T/ledger.md"
check "a new file: exit 1, printed by its own path" [ "$code:$(grep -c '^  ?? new/b.txt$' <<<"$out")" = "1:1" ]
rm -r "$T/repo/new"

printf 'two\n' >> a.txt && git commit -qam 'a fix after the taste'
run "$T/ledger.md"
check "a commit after the taste: exit 1" [ "$code" = 1 ]
check "the commit is printed" grep -q 'a fix after the taste' <<<"$out"
check "the file that differs is printed" grep -Eq '^  M[[:space:]]+a.txt$' <<<"$out"

ledger "2026-11-10: code taste passed $tasted" "2026-11-11: code taste passed $(git rev-parse --short=7 HEAD)"
run "$T/ledger.md"
check "the last event counts: exit 0" [ "$code" = 0 ]

ledger "2026-11-10: code taste passed $(git rev-parse --short=7 HEAD)" "2026-11-11: no code taste passed $tasted yet for the fix"
run "$T/ledger.md"
check "a mention inside another event counts for nothing: exit 0" [ "$code" = 0 ]

head="$(git rev-parse --short=7 HEAD)"
git checkout -q -b other "$tasted" && printf 'x\n' > c.txt && git add -A && git commit -qm 'a sibling'
ledger "2026-11-11: code taste passed $head"
run "$T/ledger.md"
check "a head without the tasted commit: exit 1" [ "$code" = 1 ]
check "it says that the branch was rebased or reset" grep -q 'rebased or reset' <<<"$out"

ledger "2026-11-10: saute plan: serial"
run "$T/ledger.md"
check "no event: exit 2" [ "$code" = 2 ]
ledger "2026-11-10: code taste passed 0000000"
run "$T/ledger.md"
check "a commit that the repo lacks: exit 2" [ "$code" = 2 ]
run
check "no ledger: exit 2" [ "$code" = 2 ]
run "$T/ledger.md" extra
check "two arguments: exit 2" [ "$code" = 2 ]
ledger "2026-11-11: code taste passed $head"
cd "$T" && run "$T/ledger.md"
check "outside a repo: exit 2" [ "$code" = 2 ]

[ "$fails" -eq 0 ] && echo "all passed" || echo "$fails failed"
[ "$fails" -eq 0 ]
