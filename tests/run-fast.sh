#!/usr/bin/env bash
# Tests the Fast mode check of tests/behaviour/run.sh, on a copy of the runner with one case, a stub pi and an agent directory of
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

# An agent directory in the state that is on: the package is listed and installed, and the config holds "enabled": true.
agent() { # <name>; prints its path
  mkdir -p "$T/$1/npm/node_modules/@diegopetrucci/pi-fast" "$T/$1/extensions"; : > "$T/$1/npm/node_modules/@diegopetrucci/pi-fast/index.ts"
  echo '{"packages": ["npm:pi-lens", "npm:@diegopetrucci/pi-fast"]}' > "$T/$1/settings.json"
  echo '{"enabled": true, "showStatus": true}' > "$T/$1/extensions/fast.json"; echo "$T/$1"
}

fails=0
run() { # <agent directory>
  rm -f "$T/bin/started"
  TMPDIR="$T/tmp" PATH="$T/bin:$PATH" PI_CODING_AGENT_DIR="$1" RUNS=1 MODELS="openai/gpt-x:medium anthropic/opus-x:medium" "$T/tests/behaviour/run.sh" one > "$T/out" 2> "$T/err"
}
check() { if eval "$2"; then echo "ok   $1"; else echo "FAIL $1"; fails=$((fails + 1)); fi; }
# No agent start loads an extension of Pi.
off() { grep -q "^fast off: .*$1" "$T/out" && ! grep -q "^fast on" "$T/out" && [ "$(grep -c . "$T/bin/started")" = 2 ] && ! grep -q -e pi-fast -e "--approve" "$T/bin/started"; }

a="$(agent on)"; run "$a"
check "on: says so" 'grep -q "^fast on: " "$T/out" && ! grep -q "^fast off" "$T/out"'
check "on: the GPT session loads pi-fast" 'grep -e "--model openai/gpt-x:medium" "$T/bin/started" | grep -q -e "-e $a/npm/node_modules/@diegopetrucci/pi-fast/index.ts --no-extensions"'
check "on: the other model does not" '[ "$(grep -c . "$T/bin/started")" = 2 ] && ! grep -e "--model anthropic/" "$T/bin/started" | grep -q pi-fast'
check "on: trusts no project file" '! grep -q -e "--approve" "$T/bin/started"'

a="$(agent no-file)"; rm "$a/extensions/fast.json"; run "$a"
check "config file missing: off" 'off "fast.json is missing"'
a="$(agent disabled)"; echo '{"enabled": false}' > "$a/extensions/fast.json"; run "$a"
check "enabled false: off" 'off "does not hold"'
a="$(agent quoted)"; echo '{"enabled": "true"}' > "$a/extensions/fast.json"; run "$a"
check "enabled as a string: off" 'off "does not hold"'
a="$(agent bad-json)"; echo '{"enabled": true' > "$a/extensions/fast.json"; run "$a"
check "bad JSON: off" 'off "not valid JSON"'
a="$(agent unlisted)"; echo '{"packages": ["npm:pi-lens", "npm:@diegopetrucci/pi-fast-other"]}' > "$a/settings.json"; run "$a"
check "package not listed: off" 'off "do not list"'
a="$(agent no-settings)"; rm "$a/settings.json"; run "$a"
check "no settings file: off" 'off "do not list"'
a="$(agent not-installed)"; rm -r "$a/npm"; run "$a"
check "package listed and not installed: off" 'off "index.ts is missing"'
# A project file of the directory that the runner starts in does not count.
a="$(agent project-only)"; echo '{"enabled": false}' > "$a/extensions/fast.json"; mkdir -p "$T/.pi"; echo '{"enabled": true}' > "$T/.pi/fast.json"
(cd "$T" && run "$a"); rm -r "$T/.pi"
check "project file only: off" 'off "does not hold"'

a="$(agent pinned)"; echo '{"packages": [{"source": "npm:@diegopetrucci/pi-fast@0.1.14"}]}' > "$a/settings.json"; run "$a"
check "package as an object with a version: on" 'grep -q "^fast on: " "$T/out" && grep -q pi-fast "$T/bin/started"'

[ "$fails" -eq 0 ] && echo "all passed" || echo "$fails failed"
[ "$fails" -eq 0 ]
