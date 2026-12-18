// The question tool of an interactive session, for a headless run of a case that has a `question-tool` file.
// It logs each call to $BT_QUESTIONS as one JSON line: `questions`, and `text`, what the agent wrote in chat since the call before.
// Line N of $BT_ANSWERS is the user's answer to the first question of call N; every other question of the call gets its first
// option. A call past the last line ends the turn, as a dialog that the user has not answered yet: it leaves $BT_QUESTIONS.wait.
import { appendFileSync, existsSync, readFileSync, writeFileSync } from "node:fs";
import { Type } from "typebox";

export default function (pi: any) {
  const log = process.env.BT_QUESTIONS!;
  const lines = (file: string): string[] => (existsSync(file) ? readFileSync(file, "utf8").split("\n").filter((l) => l.trim()) : []);
  let text = "";
  pi.on("message_end", async (event: any) => {
    if (event.message.role !== "assistant" || !Array.isArray(event.message.content)) return;
    text += event.message.content.filter((b: any) => b.type === "text").map((b: any) => b.text + "\n").join("");
  });
  const option = Type.Object({ label: Type.String({ maxLength: 60 }), description: Type.String(), preview: Type.Optional(Type.String()) });
  const question = Type.Object({
    question: Type.String(),
    header: Type.String({ maxLength: 16 }),
    options: Type.Array(option, { minItems: 2, maxItems: 4 }),
    multiSelect: Type.Optional(Type.Boolean()),
  });
  pi.registerTool({
    name: "ask_user_question",
    label: "Ask user",
    description:
      'Ask the user 1 to 4 structured questions in a dialog at the bottom of the terminal, below your message. Each question has 2 to 4 options, and the user can type an answer of their own. Put the option you recommend first, with "(Recommended)" at the end of its label.',
    promptSnippet: "Ask the user up to 4 structured questions (2-4 options each)",
    parameters: Type.Object({ questions: Type.Array(question, { minItems: 1, maxItems: 4 }) }),
    async execute(_id: string, params: any, _signal: any, _onUpdate: any, ctx: any) {
      const n = lines(log).length;
      const answers = lines(process.env.BT_ANSWERS ?? "");
      appendFileSync(log, JSON.stringify({ text, questions: params.questions }) + "\n");
      text = "";
      if (n >= answers.length) {
        writeFileSync(log + ".wait", "");
        ctx.abort();
        return { content: [{ type: "text", text: "The user has not answered yet." }], details: {} };
      }
      const parts = params.questions.map((q: any, i: number) => `"${q.question}"="${i === 0 ? answers[n] : q.options[0].label}"`);
      return { content: [{ type: "text", text: `User has answered your questions: ${parts.join(". ")}. You can now continue with the user's answers in mind.` }], details: {} };
    },
  });
}
