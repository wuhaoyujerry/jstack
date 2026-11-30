#!/usr/bin/env bash
# Tests the BASE runs of tests/behaviour/run.sh, on a copy of the runner in a Git repo with two cases and a stub pi. The case
# `broken` fails on the skills of the working tree, which hold a file that the commit lacks, and passes on those of HEAD.
# The case `flaky` fails on both. Starts no agent.
# Usage: tests/run-base.sh
set -u

src="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
T="$(cd "$(mktemp -d)" && pwd -P)"; trap 'rm -rf "$T"' EXIT
c="$T/tests/behaviour/cases"
mkdir -p "$c/broken" "$c/flaky" "$c/sound" "$T/skills" "$T/bin" "$T/tmp"; : > "$T/SCENARIOS.md"; : > "$T/SOURCES.md"; : > "$T/skills/kept"
cp "$src/tests/behaviour/run.sh" "$T/tests/behaviour/"
for n in broken flaky sound; do echo : > "$c/$n/setup.sh"; echo x > "$c/$n/prompt.txt"; done
echo '[ ! -e "$ROOT/skills/added" ]' > "$c/broken/assert.sh"; echo false > "$c/flaky/assert.sh"; echo : > "$c/sound/assert.sh"
(cd "$T" && git init -q && git add -A && git -c user.name=test -c user.email=test@example.invalid -c commit.gpgsign=false commit -qm base)
: > "$T/skills/added"
# The stub lists every model of the provider `here` and fails as an agent, so a case ends at once with its assertion. As an
# agent it reads its input first, as pi does: an input that stays open keeps it waiting, which it records.
cat > "$T/bin/pi" <<'S'
#!/bin/sh
[ "$1" = --list-models ] || { timeout 2 cat > /dev/null || : > "$(dirname "$0")/waited"; exit 1; }
printf 'provider  model\nhere      %s\n' "${2#here/}"
S
chmod +x "$T/bin/pi"

fails=0
# The run dirs of the failures stay under $T, which the exit removes.
run() { TMPDIR="$T/tmp" PATH="$T/bin:$PATH" RUNS=2 MODELS="here/gpt-x:medium here/gpt-y:medium" "$T/tests/behaviour/run.sh" "$@" < <(sleep 20) > "$T/out" 2> "$T/err"; echo "$?" > "$T/exit"; }
check() { if eval "$2"; then echo "ok   $1"; else echo "FAIL $1"; fails=$((fails + 1)); fi; }

BASE=HEAD run broken flaky sound
check "broken by the change: fails, and passes on the base" 'grep -q "^FAIL broken here/gpt-x:medium 0/2: " "$T/out" && grep -q "^BASE broken here/gpt-x:medium 2/2 on HEAD:$" "$T/out"'
check "from before the change: fails on the base too, with its run dirs" 'grep -q "^BASE flaky here/gpt-y:medium 0/2 on HEAD: /" "$T/out"'
check "a case that passes: no base run" 'grep -q "^PASS sound here/gpt-x:medium 2/2$" "$T/out" && ! grep -q "^BASE sound " "$T/out"'
check "a failure still exits 1" '[ "$(cat "$T/exit")" = 1 ]'
check "the runner's input stays open: no agent waits for it" '[ ! -e "$T/bin/waited" ]'

run broken
check "without BASE: no base run" 'grep -q "^FAIL broken " "$T/out" && ! grep -q "^BASE " "$T/out"'

BASE=no-such-ref run broken
check "unknown ref: exits 2 and names it" '[ "$(cat "$T/exit")" = 2 ] && grep -q "no-such-ref" "$T/err"'
check "unknown ref: reaches no case" '[ ! -s "$T/out" ]'

[ "$fails" -eq 0 ] && echo "all passed" || echo "$fails failed"
[ "$fails" -eq 0 ]
