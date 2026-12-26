#!/usr/bin/env bash
# Tests the Fast mode lines of tests/behaviour/run.sh, on a copy of the runner with one case, a stub pi and an agent directory of
# Pi for each state. The stub records the arguments of each agent start. Starts no agent.
# Usage: tests/run-fast.sh
set -u

src="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
T="$(cd "$(mktemp -d)" && pwd -P)"; trap 'rm -rf "$T"' EXIT
mkdir -p "$T/tests/behaviour/cases/one" "$T/skills" "$T/bin" "$T/tmp"; : > "$T/SCENARIOS.md"; : > "$T/SOURCES.md"
cp "$src/tests/behaviour/run.sh" "$T/tests/behaviour/"
echo : > "$T/tests/behaviour/cases/one/setup.sh"; echo x > "$T/tests/behaviour/cases/one/prompt.txt"; echo : > "$T/tests/behaviour/cases/one/assert.sh"
cat > "$T/bin/pi" <<'S'
#!/bin/sh
[ "$1" = --list-models ] || { echo "$*" >> "$(dirname "$0")/started"; exit 1; }
printf 'provider  model\n%s  %s\n' "${2%%/*}" "${2#*/}"
S
chmod +x "$T/bin/pi"

# An agent directory of Pi whose models.json holds the given entry for the model gpt-x of the provider openai.
agent() { # <name> <modelOverrides entry>; prints its path
  mkdir -p "$T/$1"; echo "{\"providers\": {\"openai\": {\"modelOverrides\": {\"gpt-x\": $2}}}}" > "$T/$1/models.json"; echo "$T/$1"
}
priority='{"samplingParams": {"service_tier": "priority"}}'

fails=0
run() { # <agent directory> [models]
  rm -f "$T/bin/started"
  TMPDIR="$T/tmp" PATH="$T/bin:$PATH" PI_CODING_AGENT_DIR="$1" RUNS=1 MODELS="${2:-openai/gpt-x:medium anthropic/opus-x:medium}" "$T/tests/behaviour/run.sh" one > "$T/out" 2> "$T/err"
}
check() { if eval "$2"; then echo "ok   $1"; else echo "FAIL $1"; fails=$((fails + 1)); fi; }
# One line, for the GPT model. Each of the two sessions starts, and with no extension of Pi: `-e` is the option that loads one.
on() { [ "$(grep -c "^fast " "$T/out")" = 1 ] && grep -q "^fast on: openai/gpt-x:medium: .*$1" "$T/out" && [ "$(grep -c . "$T/bin/started")" = 2 ] && ! grep -q -e " -e " "$T/bin/started"; }
off() { [ "$(grep -c "^fast " "$T/out")" = 1 ] && grep -q "^fast off: openai/gpt-x:medium: " "$T/out" && [ "$(grep -c . "$T/bin/started")" = 2 ] && ! grep -q -e " -e " "$T/bin/started"; }

a="$(agent on "$priority")"; run "$a"
check "priority: on, and names the file" 'on "$a/models.json gives it the service_tier \"priority\""'
a="$(agent fast '{"samplingParams": {"service_tier": "fast"}}')"; run "$a"
check "fast: on" 'on "\"fast\""'
a="$(agent level-on '{"samplingParamsByThinkingLevel": {"medium": {"service_tier": "priority"}}}')"; run "$a"
check "priority for the thinking level of the run only: on" 'on "\"priority\""'
a="$(agent other-level '{"samplingParams": {"service_tier": "priority"}, "samplingParamsByThinkingLevel": {"high": {"service_tier": "default"}}}')"; run "$a"
check "another tier for another thinking level: on" 'on "\"priority\""'

a="$(agent no-file "$priority")"; rm "$a/models.json"; run "$a"
check "no models.json: off" off
a="$(agent bad-json "$priority")"; echo '{"providers": {' > "$a/models.json"; run "$a"
check "bad JSON: off" off
a="$(agent no-tier '{"contextWindow": 500000}')"; run "$a"
check "entry without a tier: off" off
a="$(agent flex '{"samplingParams": {"service_tier": "flex"}}')"; run "$a"
check "another tier: off" off
a="$(agent not-a-string '{"samplingParams": {"service_tier": true}}')"; run "$a"
check "tier that is no string: off" off
a="$(agent level-off '{"samplingParams": {"service_tier": "priority"}, "samplingParamsByThinkingLevel": {"medium": {"service_tier": "default"}}}')"; run "$a"
check "another tier for the thinking level of the run: off" off
a="$(agent other-model "$priority")"; echo "{\"providers\": {\"openai\": {\"modelOverrides\": {\"gpt-y\": $priority}}}}" > "$a/models.json"; run "$a"
check "priority for another model only: off" off
a="$(agent other-provider "$priority")"; echo "{\"providers\": {\"other\": {\"modelOverrides\": {\"gpt-x\": $priority}}}}" > "$a/models.json"; run "$a"
check "priority under another provider only: off" off
# A models.json of the directory that the runner starts in does not count: Pi reads the one of its agent directory.
a="$(agent project-only '{}')"; mkdir -p "$T/.pi"; echo "{\"providers\": {\"openai\": {\"modelOverrides\": {\"gpt-x\": $priority}}}}" > "$T/.pi/models.json"
(cd "$T" && run "$a"); rm -r "$T/.pi"
check "project file only: off" off

# The answer is one for each model, and only for a model of the provider openai.
a="$(agent two "$priority")"; run "$a" "openai/gpt-x:medium openai/gpt-y:medium"
check "two GPT models: each gets its own line" '[ "$(grep -c "^fast " "$T/out")" = 2 ] && grep -q "^fast on: openai/gpt-x:medium: " "$T/out" && grep -q "^fast off: openai/gpt-y:medium: " "$T/out"'
a="$(agent claude "$priority")"; echo "{\"providers\": {\"anthropic\": {\"modelOverrides\": {\"opus-x\": $priority}}}}" > "$a/models.json"; run "$a"
check "priority for a Claude model: no line names it" 'off && ! grep "^fast " "$T/out" | grep -q anthropic'
run "$a" "anthropic/opus-x:medium"
check "no GPT model: no line" '! grep -q "^fast " "$T/out" && [ "$(grep -c . "$T/bin/started")" = 1 ]'

[ "$fails" -eq 0 ] && echo "all passed" || echo "$fails failed"
[ "$fails" -eq 0 ]
