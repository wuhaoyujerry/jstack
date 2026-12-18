// A Pi extension: the guard of the question dialog. The dialog covers the bottom of the terminal, and the user reads only the
// agent's visible text above it. Some models write that text only as the last thing of a turn, so the guard works across turns:
// - A question-tool call with no visible text since the last result of a tool is rejected: a status line from the start of
//   the turn is no background. The reason tells the agent to reply with the background and end the turn. When that turn ends,
//   the guard asks for the call again, and that call passes whatever stands above it. So does a third call in a row.
// - An answer that the user typed and that asks something, such as "explain this first", leaves its question open. When the
//   agent's reply to it ends the turn with no new call, the guard asks once for that question again in a call.
// A message of the user ends both waits.
// Install: ln -s <this file> ~/.pi/agent/extensions/question-guard.ts
const ASKS = /\?\s*$|\b(explain|elaborate|unclear|unsure|not sure|not following|confus\w*)\b|(do not|don'?t|didn'?t) (understand|get|follow)|what do you mean/i;

export default function (pi: any) {
  let text = "";
  let rejected = 0;
  let asked = false;
  let labels: string[] = [];
  let open = false;
  const again = (content: string) => pi.sendMessage({ customType: "question-guard", content, display: false }, { triggerTurn: true });
  pi.on("message_end", (event: any) => {
    const message = event.message;
    if (message.role === "user") {
      text = "";
      rejected = 0;
      asked = false;
      open = false;
    }
    if (message.role !== "assistant" || !Array.isArray(message.content)) return;
    text += message.content.filter((b: any) => b.type === "text").map((b: any) => b.text).join("");
  });
  pi.on("tool_call", (event: any) => {
    if (event.toolName !== "ask_user_question") return;
    if (text.trim() || asked || rejected >= 2) {
      text = "";
      rejected = 0;
      asked = false;
      open = false;
      labels = (event.input?.questions ?? []).flatMap((q: any) => (q.options ?? []).map((o: any) => o.label));
      return;
    }
    rejected += 1;
    return {
      block: true,
      reason:
        "The dialog was not shown: no visible text of yours stands right above it, so the user would read its questions with nothing that says what they are about. Your thinking is hidden from the user. Call no tool now. Reply with what the user needs to answer each question (the case it is about and what happens to it today, the explanation they asked for, or for a plain choice one line that names it) and end your turn. You are then asked to make this call again.",
    };
  });
  pi.on("tool_result", (event: any) => {
    if (event.toolName !== "ask_user_question") text = "";
    if (event.toolName !== "ask_user_question" || event.isError) return;
    const result = (event.content ?? []).map((b: any) => b.text ?? "").join("");
    // Each answer stands in the result as ="<answer>". One that is no option label is typed by the user.
    const typed = [...result.matchAll(/="([^"]*)"/g)].map((m) => m[1]).filter((a) => !labels.includes(a));
    open = typed.some((a) => ASKS.test(a));
  });
  pi.on("agent_end", () => {
    if (rejected) {
      // One request for each rejection: an agent that ends its turn again gets no second one.
      rejected = 0;
      asked = true;
      again("Your turn ended. Make the question call again now, with the same questions.");
    } else if (open && text.trim()) {
      again("The user now sees your text. If their typed answer left a question of the dialog open, ask that question again, alone, in a question call. If it settled the question, go on.");
    }
    open = false;
  });
}
