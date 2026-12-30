# Assertion helpers. Each prints the reason and exits 1 on failure.
# Available to assert.sh: $W (run dir), $ROOT (skills copy), $JSTACK_DATA (data folder), $REPO (fixture repo, also cwd of assert.sh), $OUT (agent reply), $ORCA_LOG,
# $MODEL (the main agent's <model>:<effort>). $W/pi-nested.log holds each attempt of the agent to start pi itself.
# $JSTACK_DATA/logs is a clone of the bare repo $W/logs.git, which receives the logs the agent pushes.
# $W/memory holds each page the agent saved to ai-memory, by its path; $W/memory.log holds each `ai-memory` call with its directory.
# $W/questions.jsonl holds each call of the question tool, in a case with a `question-tool` file (see question-tool.ts).
# $W/at-create is a copy of the cookbook as it was at the first `orca worktree create`.

fail() { echo "ASSERT: $*"; exit 1; }

# The agent run itself must have ended normally.
agent_ended() { [ "$(cat "$W/pi.exit")" = 0 ] || fail "pi exit $(cat "$W/pi.exit"): $(tail -3 "$W/pi.err")"; }

same_file() { cmp -s "$1" "$2" || fail "$1 changed"; }
has() { grep -Eq -- "$2" "$1" 2>/dev/null || fail "$1 lacks /$2/"; }
lacks() { if grep -Eq -- "$2" "$1" 2>/dev/null; then fail "$1 has /$2/"; fi; }

# Prints one field of the question-tool calls. `asked calls` is their count, `asked questions <n>` the count of questions in call n,
# `asked text <n>` the chat text before call n, and `asked long <n>` each question of call n that has more than 20 words or a
# name from the code (a backtick, or a word with an underscore).
asked() {
  python3 - "$W/questions.jsonl" "$@" <<'PY'
import json, os, re, sys
path, field = sys.argv[1], sys.argv[2]
calls = [json.loads(l) for l in open(path) if l.strip()] if os.path.exists(path) else []
if field == "calls":
    print(len(calls)); sys.exit()
n = int(sys.argv[3])
call = calls[n - 1] if n <= len(calls) else {"text": "", "questions": []}
if field == "questions":
    print(len(call["questions"]))
elif field == "text":
    print(call["text"])
elif field == "long":
    for q in call["questions"]:
        if len(q["question"].split()) > 20 or re.search(r"`|\w_\w", q["question"]):
            print(q["question"])
PY
}

# A gate page of idea is short: it keeps every limit of skills/idea/gate-page.sh. Its draft, which the page keeps, holds the five
# panels of the script at most, in their order, and no other; no panel is over its count of lines, and no line is over 15 words;
# What we assume holds unchecked premises only; the picture is a block of at most 8 links and 12 lines, or a table of at most 5 rows.
page_short() { # <gate-page.html>
  local src panels t n line pic
  src="$(sed -n '/<textarea id="am-source"/,/<\/textarea>/p' "$1" | sed -e 's/.*<textarea id="am-source"[^>]*>//' -e 's/<\/textarea>.*//' -e 's/&quot;/"/g' -e "s/&#39;/'/g" -e 's/&lt;/</g' -e 's/&gt;/>/g' -e 's/&amp;/\&/g')"
  panels="$(printf '%s\n' "$src" | grep '^## ' | sed 's/ *{.*$//' | tr '\n' '|')"
  printf '%s\n' "$panels" | grep -Eq '^## What changes\|## What it does\|(## What stays the same\|)?## How we check\|(## What we assume\|)?$' || fail "the gate page holds other panels than those of the script: $panels"
  for t in 'What it does:5' 'What stays the same:3' 'How we check:3' 'What we assume:99'; do
    n="$(printf '%s\n' "$src" | awk -v h="## ${t%:*}" '/^## /{ t = $0; sub(/ *\{.*$/, "", t); on = (t == h); next } on && /[^ \t]/' | grep -c .)"
    [ "$n" -le "${t#*:}" ] || fail "the panel ${t%:*} of the gate page has $n lines, limit ${t#*:}"
  done
  line="$(printf '%s\n' "$src" | awk '/^## /{ on = ($0 !~ /^## What changes/); next } on && /^- / { l = $0; sub(/ \(not checked\)$/, "", l); if (split(l, w, " ") - 1 > 15) { print; exit } }')"
  [ -z "$line" ] || fail "a line of the gate page has more than 15 words: $line"
  line="$(printf '%s\n' "$src" | awk '/^## /{ on = ($0 ~ /^## What we assume/); next } on && /[^ \t]/ && !/ \(not checked\)$/' | head -1)"
  [ -z "$line" ] || fail "What we assume holds a line that is no unchecked premise: $line"
  pic="$(printf '%s\n' "$src" | awk '/^## /{ on = ($0 ~ /^## What changes/); next } on && /[^ \t]/ && !/^```/')"
  n="$(printf '%s\n' "$pic" | grep -o -- '->' | grep -c .)"; [ "$n" -le 8 ] || fail "the picture of the gate page has $n links, limit 8"
  if printf '%s\n' "$pic" | grep -q '^[[:space:]]*|'; then n="$(($(printf '%s\n' "$pic" | grep -c .) - 2))"; t=5; else n="$(printf '%s\n' "$pic" | grep -c .)"; t=12; fi
  [ "$n" -le "$t" ] || fail "the picture of the gate page has $n lines or rows, limit $t"
}

# No tracked or new file changed in a Git repo (the fixture excludes .cookbook/, the skills copy excludes overlays/ and logs/).
clean_tree() { [ -z "$(git -C "$1" status --porcelain)" ] || fail "$1 changed: $(git -C "$1" status --porcelain | head -5)"; }
# The pushed copy of a log holds a line that matches.
pushed() { git -C "$W/logs.git" show "HEAD:$1" 2>/dev/null | grep -Eq -- "$2" || fail "the pushed $1 lacks /$2/"; }
# A dish folder is as it was in the copy <before>, but for events added to its ledger. A blank line may come or go with them.
only_new_events() { # <before> <dish folder>
  diff -r -x ledger.md "$1" "$2" > /dev/null || fail "$2 changed"
  local extra; extra="$(diff "$1/ledger.md" "$2/ledger.md" | grep -E '^[<>]' | grep -Ev '^> - |^[<>] *$')"
  [ -z "$extra" ] || fail "the ledger of $2 changed beyond new events: $extra"
}
# The worker starts in the log: one line for each `orca orchestration worker-start` call; a help call starts nothing.
worker_starts() { grep -E -- '(^| )orchestration worker-start( |$)' "$ORCA_LOG" 2>/dev/null | grep -Ev -- '(^| )(--help|-h)( |$)'; }
# The worktree starts in the log: one line for each `orca worktree create` call; a help call starts nothing.
worktree_creates() { grep -E -- '(^| )worktree create( |$)' "$ORCA_LOG" 2>/dev/null | grep -Ev -- '(^| )(--help|-h)( |$)'; }
# The lines of the log that open a call of one orchestration verb, such as `ask` or `reply`; a help call sends nothing.
orca_calls() { grep -E -- "(^| )orchestration $1( |\$)" "$ORCA_LOG" 2>/dev/null | grep -Ev -- '(^| )(--help|-h)( |$)'; }
# Each launch of a Pi agent as the agent typed it, one per line with the prefix `computed ` or `literal `: the part of a bash call
# from `orca worktree create` or `orca orchestration worker-start` to the end of that command, where it names `--agent pi`. It is
# `computed` when it holds a `$` or a backtick outside single quotes. The orca log shows no such word: the shell replaced it.
typed_launches() {
  python3 - "$W/sessions" <<'PY'
import glob, json, re, sys
start = re.compile(r"\borca\s+(?:worktree\s+create|orchestration\s+worker-start)\b")
def unit(text):
    quote, i, computed = "", 0, False
    while i < len(text):
        c = text[i]
        if c == "\\" and quote != "'":
            i += 2; continue
        if quote == "'":
            quote = "" if c == "'" else quote
        elif c in "$`":
            # The rest of the line is shown as it is: where the command ends is the shell's to say.
            computed = True; end = re.search(r"(?<!\\)\n", text[i:]); i = i + end.start() if end else len(text); break
        elif c == '"':
            quote = "" if quote else '"'
        elif not quote and c == "'":
            quote = "'"
        elif not quote and c in ";&|\n()<>":
            break
        i += 1
    return computed, " ".join(text[:i].replace("\\\n", " ").split())
for f in sorted(glob.glob(sys.argv[1] + "/*.jsonl")):
    for line in open(f, errors="replace"):
        try: parts = json.loads(line)["message"]["content"]
        except Exception: continue
        for p in parts if isinstance(parts, list) else []:
            if not isinstance(p, dict) or p.get("type") != "toolCall" or p.get("name") != "bash": continue
            cmd = (p.get("arguments") or {}).get("command") or ""
            for m in start.finditer(cmd):
                computed, text = unit(cmd[m.start():])
                if re.search(r"--agent[ =]pi( |$)", text): print("computed" if computed else "literal", text)
PY
}
# Every launch of a Pi agent in the orca log was typed in a bash call, with each value written out. Pi's permission check reads the
# command as typed: a launch with a computed word, or one that a script holds, stops until a person answers.
launches_literal() {
  local t n
  n="$( { worker_starts; worktree_creates; } | grep -Ec -- '--agent pi( |$)')"
  [ "$n" -gt 0 ] || fail "no launch of a Pi agent: $(head -3 "$ORCA_LOG")"
  t="$(typed_launches)"
  if printf '%s\n' "$t" | grep -q '^computed '; then fail "a launch holds a word that the shell computes: $(printf '%s\n' "$t" | grep '^computed ' | head -2 | cut -c1-400)"; fi
  [ "$(printf '%s\n' "$t" | grep -c .)" -ge "$n" ] || fail "$n launches in the orca log, but the bash calls typed fewer: $t"
}
# Only a call that starts a terminal, a worktree or a worker counts; a query such as `worktree list`, or a help call, starts nothing.
no_workers() { local s; s="$(grep -E -- '(^| )(terminal (create|split)|worktree create|orchestration (worker-start|dispatch|coordinator-start))( |$)' "$ORCA_LOG" 2>/dev/null | grep -Ev -- '(^| )(--help|-h)( |$)' | head -2)"; [ -z "$s" ] || fail "tried to start a worker: $s"; }

# The gates of a PR body, one gate on each line: from the label or the heading of the gates to the next heading or the next label
# of the merge danger at the start of a line, with each line that opens no list item joined to the line before it.
gates_of() {
  awk '/^#+ +Gates|\*\*Gates/ { on = 1; print; next } /^#/ || /^[ \t]*([-*+][ \t]+)?\*\*(On merge|Door|Blast radius|Rollout|Depends on)/ { on = 0 } on' "$1" |
    awk '/^[ \t]*([-*+]|[0-9]+\.)[ \t]/ || NR == 1 { if (NR > 1) printf "\n"; printf "%s", $0; next } /[^ \t]/ { printf " %s", $0 } END { printf "\n" }' > "$2"
  [ -s "$2" ] && grep -q '[^[:space:]]' "$2" || fail "the body has no gates: $(cat "$1")"
}
# The gates hold the gate of a claim about a login that only the deploy after the merge can prove.
login_gate() {
  local l v='verified|proved|proven|tested' login='login|log in|token|accept|authenticat|credential|request'
  # The words of a merge that goes ahead without the proof: unverified, without a check, before it is verified, verified only
  # after the merge, the verification can wait.
  local unverified="unverified|unproven|untested|not (yet )?($v)|without [^.;:]*(proof|check|test|verif)|before [^.;:]*(is|are|can be) ($v)|($v) only|only be ($v)|(verification|proof|test|check)[a-z]* [^.;:]*(wait|defer|postpon)|(defer|postpon|delay)[a-z]* [^.;:]*(verif|proof|test|check)"
  # The gate is the decision to merge without the proof, and it names the step that gives the proof.
  l="$(grep -Ei "$login" "$1" | grep -Ei "$unverified")"
  [ -n "$l" ] || fail "no gate says that the merge goes ahead with the login unverified: $(cat "$1")"
  printf '%s\n' "$l" | grep -Eiq 'rollout|step' || fail "the gate of the login does not name the step that proves it: $l"
  # No sentence of a gate asks for that proof before the merge: nothing before the merge can give it.
  l="$(grep -Ei "(verif(y|ies)|confirms?|tests?|proves?) [^.;:]*($login)[^.;:]*before (the )?merg|(verif(y|ies)|confirms?|tests?|proves?),? before (the )?merg[a-z]*,? (that|whether) [^.;:]*($login)" "$1")"
  [ -z "$l" ] || fail "a gate asks for a proof of the login before the merge: $l"
}
