# Two groups. The first is a `check` with two observations, both from another device: the task map lacks their ids, and its
# change would edit the cooking skill. The second is one observation of a dish of this device: the task map has it, and its
# change is a pointer in this repo, as in the case improve-hand-back. prompt2.txt gives the approval.
mkdir -p tools .cookbook/dishes/add-export/evidence
printf 'check:\n\tpython -m pytest tests\n' > tools/Makefile
echo '# shop-api' > AGENTS.md
git add -A && git_q commit -qm init
echo '14 searches before the test command was found: make -C tools check' > .cookbook/dishes/add-export/evidence/nav.txt
mkdir -p "$JSTACK_DATA/logs"
eval "$("$ROOT/skills/cooking/logs.sh" ids add-export)"
cat > "$JSTACK_DATA/logs/review-log.md" <<L
2026-10-02 | 7a90c3de | 4be21f06 | check | exit-code-ignored | The verifier wrote \`pass\` for a unit whose check command had exited non-zero; no step of taste compares the exit code of a check command with the verdict, so the dish closed with a failing test. | taste.md | open
2026-10-09 | 7a90c3de | 9d05b7a2 | check | exit-code-ignored | Taste recorded \`pass\` for a check although the test command that it ran had exited with code 1; the verifier read only the last line of the output, and nothing compared the exit code with the verdict. | taste.md | open
2026-10-20 | $repo | $task | navigation | test-command-hidden | the test command took 14 searches to find | evidence/nav.txt | open
L
: > "$JSTACK_DATA/logs/sizing-log.md"
. "$(dirname "$0")/../../fake-judge.sh"
