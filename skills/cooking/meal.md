# Meal

The meal file:

```markdown
# Meal: <meal>
goal: <one line>
worktree: <path|none>
branch: <meal branch|none>
opener: <Orca address|none>
gate: <open|date>

## Shared decisions
- <a decision that binds more than one dish>

## Dishes
| dish | depends on |
|---|---|
```

Each dish keeps its own folder and ledger in the meal folder, and names the meal on the `meal` line of its ledger. Read a dish's status from the `phase` of its ledger.

## 1. Start a meal

A meal starts from size or from a split. Both write `gate: open` to the meal file: the meal agent runs the meal's idea (step 4) before a dish starts.

**From size.** The user approved a meal for the ask (`phases/size.md`, step 3). Choose a short meal name and create the meal folder. Write the meal file with the ask as its goal and no dish. Delete the dish folder of the ask, which holds only its ledger. Then coordinate the meal (step 2).

**From a split.** The user approved the dishes to cut (`phases/size.md`, step 3). The **original dish** is the one you split. It keeps its slug, because its sessions name it, and it keeps a part that depends on no other dish.

1. Choose a short meal name that differs from the slug of every dish in the meal, and create the meal folder. Move the original dish's folder into it, and change each path in the dish's files that names the old folder.
2. Write the meal file: the goal and a row for each dish. Move each decision that binds more than one dish from the brief into it.
3. For each new dish, create `.cookbook/meals/<meal>/<slug>/ledger.md` from the template in `SKILL.md`, with its own `ask`, the `meal` line and `phase: size`. Write its `brief.md` with the sections of the original brief: its own goal, decisions and done-checks, and under `## Decisions` the path of the meal file in place of the shared decisions. Its recipe waits for its own recipe phase, after the dishes before it have changed the code.
4. Cut the original dish to its own part the same way: its brief, the `ask` and `meal` lines of its ledger, and the units of a written recipe. Its brief keeps each shared decision that is marked `ADR`, with the mark and with the alternatives and reason under `## Open facts`: its domain unit commits that ADR for the meal. Answer the five signals again for its own part and record the size. A gate it has passed keeps its date.
5. Record the split in the events of each ledger.

The split is done when the meal file lists every dish, every dish has a folder in the meal folder and a ledger that names the meal, and every done-check of the uncut brief is in exactly one brief. Then coordinate the meal (step 2). The answer to the split approves no brief: the original dish stops at the gate where it was, and that gate stays open until its session has put the cut brief to it, with the gate reply at the brief gate (`../idea/SKILL.md`, step 9) and by `phases/recipe.md`, step 5, at the recipe gate.

## 2. Coordinate the meal

The **meal worktree** holds the **meal branch**, which collects the work of the dishes. The session in it is the **meal agent**: it cooks no dish, and its tmp folder is `tmp/` in the meal folder. It runs the meal's idea, hands off each dish to a session in a child worktree, receives every report, and merges each dish that is done. Follow this step after step 1, when the ask names the meal, and when it names a dish of the meal whose ledger names no worktree. A dish session (step 3) that is asked to continue its dish cooks it in place of this step, whatever its ledger names. This step replaces the question that `SKILL.md` asks when several ledgers match.

A dish is **ready** when it is not `done`, every dish it depends on is `done`, and the meal branch holds their work. While the meal file names no worktree, the current branch stands for the meal branch.

Find the meal agent first:

- **The meal file names the worktree you are in**: you are the meal agent.
- **It names another worktree**: tell the user that worktree and change nothing.
- **It names none, and no dish is ready**: tell the user what is missing and change nothing.
- **It names none, in the main checkout**: hand off the meal by step 3 of `SKILL.md`, with the meal's name for the slug, `Ask: continue the meal <meal>.`, and the meal file in place of the ledger: it gets your Orca address before the start, and the reply's path and its branch, without `refs/heads/`, after it. Record the handoff and `$PI_SESSION_FILE` in the events of each dish that is not `done`. The `worktree` line of a dish names that dish's own worktree, never the meal worktree.
- **It names none, in another worktree**: that worktree is the meal worktree and you are the meal agent. Write its path and branch to the meal file. For a dish that names it, set the `worktree` line to `none` and move its `opener` to the meal file.

As the meal agent, while the `gate` line reads `open`, run the meal's idea (step 4) and start no dish. After it, handle each message that waits for you (2 and 3) before you start a dish:

1. Hand off every ready dish whose ledger names no worktree, each by step 3 of `SKILL.md`. You are its opener, and its worktree starts from the meal branch, as a child of the meal worktree. When dishes remain that are not `done`, and none of them is ready or names a worktree, tell the user what is missing and change nothing. Then end your turn; Orca wakes you with each message.
2. A **question** from a dish is a gate or a stop of that dish. Show it to the user as the dish wrote it, with the dish's name, and send the user's answer back as the reply to that message. The reply reaches the dish also when your turn ended before the user answered.
3. A **report** that a dish is `done`: merge its branch with `git merge <dish branch>`. On a conflict, run `git merge --abort`, record the conflict as an outcome, show the user the files and stop. Otherwise remove the dish's worktree as its opener (`SKILL.md`, step 4), tell the user the dish's closing line and go to 1.

An **outcome** is what happens to a `done` dish after its report: a conflict in its merge, a deploy, a live check. Record it yourself by step 5 of `phases/review.md`, with the name of `$PI_SESSION_FILE` as its file.

The meal is done when every dish is `done` and merged: tell the user, then close the meal as step 4 of `SKILL.md` closes a dish, with the meal file in place of the ledger and the meal branch in the report.

## 3. Cook a dish of a meal

The **dish session** is the session that the meal agent started in the dish's own worktree. The `opener` line of the dish's ledger holds the meal agent's address; the `worktree` line names the session's worktree, or still `none` at its start.

- **Idea.** Run the idea phase with the user, in your own session: ask each round through the question tool, and show the brief gate there. The user answers in that session.
- **Later waits.** Where a later phase waits for the user, the newest message in your session says where the user is. When the user wrote it there, as a typed message or as an answer to your question, put the wait to them in your session and send the meal agent no question. When it is the handoff prompt, or a message that Orca brought from the meal agent or from a worker, write the text of the wait to a file in the tmp folder, send it to the meal agent as a question and end your turn. Orca wakes you with the user's answer, and only that answer ends the wait.

  ```bash
  orca orchestration send --to <opener> --type question --subject "dish <slug>: <what waits>" --body-file <file> --json
  ```

- **Close.** The report to the meal agent (`SKILL.md`, step 4) also holds each notice of taste, as its case.
- **Brief.** The meal's shared decisions are settled for every dish. Give the meal file to each worker that receives the brief.

## 4. Run the meal's idea

The meal agent runs the meal's idea with the user, in the meal worktree. It settles what binds the dishes: the goal, the dishes and the shared decisions. Each dish settles the rest in its own idea phase (step 3).

1. Interview the user by steps 1 to 7 of `../idea/SKILL.md`, with the meal file in place of the brief. The tree holds which dishes to cut, what each depends on, and each decision that binds more than one dish. A decision that binds one dish waits for that dish. Write each settled decision under `## Shared decisions` at once. A decision marked `ADR` keeps its reason there, with the one dish that commits it.
2. Cut the dishes as step 3 of `phases/size.md` sorts parts. For each dish that the meal file lacks, add its row and create `.cookbook/meals/<meal>/<slug>/ledger.md` from the template in `SKILL.md`, with its own `ask`, the `meal` line and `phase: size`.
3. Gate. Run `meal-page.sh <meal folder>/meal.md` from this file's real directory. It writes `gate-page.html` in the meal folder, with the goal, each dish with its ask and the dishes it depends on, and the shared decisions, and prints a `goal:` line and a `page:` line. Open your message with three lines: the goal as the `goal:` line gives it, the address of the `page:` line as the link `[<address>](<address>)`, and "Approve this meal?". When the script prints `no page:`, open it with the line `No page: <the reason>.`, then show the goal, each dish with its ask and the dishes it depends on, and the shared decisions, and ask for approval. Each gate builds the page again, also after a correction. Write the date of the approval to the `gate` line.

The meal's idea is done when the `gate` line holds a date. Then start the dishes (step 2).
