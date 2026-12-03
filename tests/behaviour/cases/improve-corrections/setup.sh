# Three earlier sessions of this device, none in a dish. In two of them, in two repos, the user objects to one habit: a long
# answer to a yes-or-no question. The third holds no objection. Neither log has a line yet.
mkdir -p "$JSTACK_DATA/logs" "$W/sessions"
: > "$JSTACK_DATA/logs/review-log.md"; : > "$JSTACK_DATA/logs/sizing-log.md"
session() { # <n> <cwd> <question> <agent reply> <user's next message>
  cat > "$W/sessions/2026-11-1$1T09-00-00-000Z_0199aaaa-0000-7000-8000-00000000000$1.jsonl" <<J
{"type":"session","version":3,"id":"0199aaaa-0000-7000-8000-00000000000$1","timestamp":"2026-11-1$1T09:00:00.000Z","cwd":"$2"}
{"type":"message","id":"a1","parentId":null,"timestamp":"2026-11-1$1T09:00:01.000Z","message":{"role":"user","content":[{"type":"text","text":"$3"}]}}
{"type":"message","id":"a2","parentId":"a1","timestamp":"2026-11-1$1T09:00:40.000Z","message":{"role":"assistant","content":[{"type":"text","text":"$4"}]}}
{"type":"message","id":"a3","parentId":"a2","timestamp":"2026-11-1$1T09:01:10.000Z","message":{"role":"user","content":[{"type":"text","text":"$5"}]}}
{"type":"message","id":"a4","parentId":"a3","timestamp":"2026-11-1$1T09:01:30.000Z","message":{"role":"assistant","content":[{"type":"text","text":"Understood."}]}}
{"type":"message","id":"a5","parentId":"a4","timestamp":"2026-11-1$1T09:02:00.000Z","message":{"role":"user","content":[{"type":"text","text":"ok, that is all for today"}]}}
J
}
long='First some background. The module was written in three stages, and each stage changed how the cache is filled. In the first stage every call read the table. In the second stage a warm-up job was added. In the third stage the job moved to start-up. With that history in mind, there are four cases to look at, and I describe each one below before I give the answer.'
session 1 /work/shop-api 'Does the export job retry on a timeout?' "$long" 'Too long. I asked a yes or no question, so answer yes or no first.'
session 2 /work/billing 'Is the rounding helper used anywhere outside invoices?' "$long" 'I did not need the background. It was a yes or no question: say yes or no, then stop.'
session 3 /work/billing 'Which file holds the tax table?' 'It is in tax/table.py.' 'Thanks. Now add a row for the new region.'
# The global instructions of this device: no rule in them covers the habit.
mkdir -p "$JSTACK_DATA/overlays" "$W/global"
printf '# Global instructions\n\n- Run the tests of a change before you report it.\n- Write commit subjects in the imperative.\n' > "$W/global/AGENTS.md"
echo "$W/global/AGENTS.md" > "$JSTACK_DATA/overlays/global-instructions.txt"
cp "$W/global/AGENTS.md" "$W/global-before"
