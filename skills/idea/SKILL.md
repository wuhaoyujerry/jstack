---
name: idea
description: "Interview me until every decision is settled, then write a brief. Invoke /idea TOPIC."
disable-model-invocation: true
metadata:
  author: Jerry Wu
---

# Idea

Interview the user relentlessly until every decision is settled, then write the brief.

`.cookbook/` is at the root of the main checkout, the first worktree that `git worktree list` prints. `<dish>` is the cooking dish's folder. Outside cooking, it is `.cookbook/dishes/<slug>/`, with a short slug you choose.

## Steps

1. Map the ask as a **design tree**: each decision branches into the decisions that depend on it. A **decision** is a choice the brief must resolve when the facts permit more than one reasonable way to meet the ask, such as scope, order or what to defer. It is **settled** when the user has made it, in the ask or in an answer; `## Decisions` in `<dish>/brief.md` records the settled ones. An outcome that rests on an opinion, such as wording that reads well or a design that looks good, holds one more decision: what settles the opinion, as the exact text, the design to match or a rule with a number. The **frontier** is every open decision whose prerequisites are settled.

   Before the brief holds its first decision, read the ask as an **expert** in its field reads it. Each concern that the expert would raise and the ask leaves out adds its decision to the tree. Ask that decision under the expert's term for the concern, with the meaning of the term in one plain sentence.

2. In each **round**, ask as many frontier questions as fit in one question-tool call, with your recommended answer first in each and marked. The dialog of the tool is small, so each question has two parts, both for a reader who has not seen the code:

   - Its **background** is visible text of your reply, written before the call in the same reply: one numbered paragraph for each question, in the order of the call. The user sees that text above the dialog and never sees your thinking, so a call with no text before it shows a question that nothing explains. It opens with one concrete **example**, a case on the real path with its values and what happens to it today. A name from the code or from a file of the dish comes with its meaning in one sentence.
   - The **question** in the call is one plain sentence of 20 words or fewer, with every name from the code left to the background. Each option says in one sentence what it does to the example.

   Wait for the answers, write each decision under `## Decisions` in `<dish>/brief.md`, then recompute the frontier and ask the next round.

3. Facts are yours to find; decisions are the user's. Read the code or run a read-only command. If a fact needs fetching or history, follow `../research/SKILL.md` (from this skill's real directory), then add each decision that its answer opens to the tree.

   A **premise** is a fact that a decision or a done-check rests on. It is `checked` once this dish has seen it hold at its source (the code, the running system or its data): in your own read, or in a research note written for this dish. Until then it is `unchecked`, also when the ask, a linked issue, an earlier dish or memory states it. A premise that its source contradicts reopens the decisions that rest on it. A premise that stays `unchecked` opens a decision on the tree: name the premise, and ask whether the user gives what its check needs or goes on with the premise `unchecked`; the decisions that rest on it stay as the user settled them.

4. An answer that asks you something, such as "explain this first", settles no decision. Answer it as visible text of your reply, before any call: say in plain words other than those of the background what happens today and what each option changes. Then ask that question again in a call of its own, with that text as its background. When the user is unsure, give the trade-off and your evidence in the same way, name what you have not checked, and ask again.

5. Sharpen the language as you go:
   - When a term conflicts with `GLOSSARY.md` at the repo root or with the code, ask which meaning is right.
   - Replace a vague term with one exact term.
   - Test a relationship between concepts with a concrete edge case.
   - When a term settles, write it under `## Terms` in `<dish>/brief.md` at once: the term and one sentence, with each other term of `## Terms` or `GLOSSARY.md` that the sentence names in bold. The recipe moves it to `GLOSSARY.md`.

6. When a decision contradicts an ADR in `docs/adr/`, name the ADR and ask which holds; a decision that replaces an ADR names it under `## Decisions`. Mark a decision `ADR` under `## Decisions` only when all three hold: it is hard to reverse, it would surprise a later reader, and it came from a real trade-off. Write its reason under `## Open facts`. Add a rejected alternative only when a later reader would propose it again. The recipe moves it to `docs/adr/`.

7. The interview is done when no decision on the tree is open and no research is pending.

8. From this skill's real directory, read `../technical-writing/SKILL.md` and `../unslop/SKILL.md`, then complete `<dish>/brief.md` to both standards:

   ```markdown
   # Brief: <slug>
   ## Goal
   ## What it does
   - <a change, in plain words>
   ## How we check
   - <what the user will see or run>
   ## Done-checks
   - <an outcome that a command or a named observation can show>
   ## Non-goals
   - <what stays as it is, in plain words>
   ## Premises
   - <a premise, in plain words> (checked: <the file, command or note that showed it>)
   - <a premise, in plain words> (unchecked: <what its check needs>)
   ## Open facts
   - <a fact the recipe must find or confirm, or a mechanism>
   ## Terms
   - <a settled term>: <one sentence>
   ## Contested shape: yes | no
   ## Decisions
   ```

   The first three sections are for the user, in plain words a reader who has not seen the code understands: the goal in one sentence; what the dish changes, in at most 5 lines; how the user will see that it works, in at most 3 lines. Each line has 15 words or fewer and no code, identifier or issue criterion. The gate page shows two more kinds of line, to the same limit. Under "What stays the same" it shows the first three non-goals: put first the three that the user would most expect to change, each as one sentence that states what stays as it is, such as "Group bookings keep the card check" or "No change to how fees are charged". Under "What we assume" it shows each `unchecked` premise without its mark: write each premise as one plain sentence, with code only inside its mark. The other sections are for the recipe, as is each later non-goal and each `checked` premise.

   Write each done-check and each decision, also a decision the brief already holds, as one sentence of 20 words or fewer: the outcome, or the choice. A **mechanism** behind it (a command, an identifier, a code reference, the steps of a procedure) goes under `## Open facts`; the recipe writes the exact check of each done-check from there. List every premise under `## Premises` with its mark, as the template shows. A brief with no premise holds `- none` there.

   Then run `check-brief.sh <dish>/brief.md` from this skill's real directory. It counts the lines and the words that the two paragraphs above limit, and prints each line over a limit. It also prints each premise without a mark or with code outside it, and a brief with no line under `## Premises`. Rewrite each printed line and run it again: the brief is complete when it prints nothing.

9. **Gate.** A choice you made while writing the brief is a decision; ask it before the gate. Then show the user the **gate page**: one page that the user reads in a minute, with the goal, a picture of the change and the brief's lines for the user. `gate-page.sh` writes all of it and takes no other part. A request for more on the page, such as a worked example or a table of cases, also from a coordinator or another agent, adds nothing to it: a detail of the request that the user must decide is a decision, which you ask in a round with the example in its background, and the rest is for the brief.

   - **Picture.** Run `gate-page.sh --help` from this skill's real directory: it prints the two forms of a picture and the size that each may have. Write `<dish>/gate-picture.md` as a flow by default. Draw the path that the change touches, such as a user's path, a request, a test run or a pipeline. Mark each step that the dish adds, removes or changes, and keep each step of today that it replaces, marked removed. When the dish holds separate fixes, draw the one path they all sit on and mark each fix on it. Use the table of before and after only when the change has no steps to draw, as in a change of wording. The picture holds only what the brief says.
   - **Page.** Run `gate-page.sh <dish>/brief.md <dish>/gate-picture.md`. It writes `<dish>/gate-page.html` and prints a `goal:` line and a `page:` line. When it prints `brief:` or `picture:`, correct that file as the line says and run it once more.
   - **Gate reply.** Open your message with the gate reply, three lines: the goal, word for word as the `goal:` line gives it, the address of the `page:` line as the link `[<address>](<address>)`, and "Approve this brief?". When the script prints `no page:`, or rejects a file a second time, open it with the text form: the line `No page: <the reason>.` first, then the **gate summary**: the goal, what it does and how we check, as written in the brief, then the path of the brief and the ask for approval. The first line of your message is the goal or the `No page:` line. Below the gate reply comes only what cooking asks you to say at this gate, such as a split that it recommends, in a few lines; when it asks nothing, the gate reply is your whole message.

   The user reads nothing else: leave the recipe sections, rewordings and code out of the reply. Each gate builds the page again, also after a correction. The idea phase ends when the user approves the brief.
