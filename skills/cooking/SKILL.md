---
name: cooking
description: "Jerry's dev workflow: size, idea, recipe, saute, taste and review. Use only when the user says \"start cooking\" or invokes /cooking DISH."
metadata:
  author: Jerry Wu
---

# cooking

A **dish** is one piece of work that cooking takes from the ask to review. The **cookbook** is `.cookbook/` at the root of the **main checkout**: the first worktree that `git worktree list` prints. Every worktree of the repo shares that one cookbook. Each dish keeps its state in its **dish folder**: `.cookbook/dishes/<slug>/`, or `.cookbook/meals/<meal>/<slug>/` for a dish of a meal. In this skill's files, `.cookbook/` is that directory and `<dish>` is that folder. Give workers absolute paths to it.

Each other worktree that a ledger or a meal file names holds a **cookbook link**: a symlink `.cookbook` at its root to the cookbook, so the user sees the dish's files beside its code. When you write a worktree's path to a `worktree` line, create the link there unless it exists: `ln -s <main checkout>/.cookbook <worktree>/.cookbook`. Then run `git -C <worktree> check-ignore -q .cookbook`; if that fails, append the line `.cookbook` to the repo's exclude file (step 1). That line ends without a slash, so it matches the link; `.cookbook/` matches a directory only.

A **meal** is one goal cooked as several dishes. Its **meal folder**, `.cookbook/meals/<meal>/`, holds the folders of its dishes and the meal file, `meal.md`, that lists them. When the ask names a meal, or a ledger names one on its `meal` line, read [`meal.md`](meal.md) before you resume or start a dish.

A **tmp file** is one that nothing reads after the dish is done: the text of a message or a pull request, a log that is no evidence, a scratch copy. Write every tmp file in the dish's **tmp folder**, `<dish>/tmp/`, and give workers that path.

## 1. Resume or start

Resolve symlinks to find this skill's real directory, which holds `logs.sh`. First run `logs.sh context` in the repo of the ask. It only reads. It prints the data folder, each overlay, each saved fact as its page and title, and each ledger of the cookbook with its folder, phase, worktree and ask.

If the ask reports what happened to a `done` dish after its run, follow step 5 of `phases/review.md` on that ledger; if it reports an issue to fix, also **reopen** the dish. Otherwise, if a ledger that `logs.sh context` lists matches this ask and is not `done`, **resume** it; when several match, first ask which. Otherwise choose a short slug that no dish folder has and create `.cookbook/dishes/<slug>/ledger.md` from the template below. Before you create it, run `git -C <main checkout> check-ignore -q .cookbook/x`; if that fails, append `.cookbook/` to the file that `git rev-parse --git-path info/exclude` prints.

To **resume**, rebuild the position from disk, not from the session. A dish whose ledger names a worktree continues only in a session there: anywhere else, tell the user the worktree and change nothing. Run `logs.sh dish <folder>` with the folder that `logs.sh context` lists: it prints the meal file of the dish's meal, the ledger, each other `.md` file at the top of the dish folder and the path of each file in its subfolders. Read them there: each `.md` file prints in full, as it is on disk, so an edit of one starts from that text. Then check `git status`, the dish's worktrees and its workers. A gate is passed only when the ledger has its date. A unit is `pass` only when its evidence file exists; run the check of every other started unit again. Tell the user the phase and the next step in one line, then continue. A gate that you show in the same message takes the place of that line.

To **reopen**, add one unit to the ledger for each issue, with a check that fails now. Set `phase` to `saute` and record the event. Then hand off the dish if it is at a handoff point (step 3); otherwise run saute, taste and review again. An issue that is a missed requirement takes the deviation route in `phases/saute.md`.

The facts that `logs.sh context` lists are those that earlier reviews saved about this project (`phases/review.md`, step 3), each as its page and its title; it names a saved page that this device cannot read. On entering a phase, and before a check or a worker spec, read each page whose title bears on that work: `logs.sh facts <page> ...` prints them in full. Take a fact from there before you look for it elsewhere, and give a worker that builds or checks the facts its task needs.

Write each state change to the ledger before the next action. An event that gives the result of a step comes in a later command than the step, after you have read its output; so does a message that names the result.

The **data folder** that `logs.sh context` prints is this device's, outside every skills checkout; `logs.sh data` prints it alone. The optional private overlay directory is `overlays/` in the data folder. Each `.md` file at the top of that directory is an **overlay** that starts with an applicability rule, and `logs.sh context` prints each one; apply an overlay only to the repos it matches. Missing overlays are normal. Give workers absolute overlay paths when needed.

Keep work-specific rules in that private overlay directory, never inside this skill.

## 2. Run the phases

A new dish starts with the `size` phase, which chooses the phases that follow. On entering a phase, read `phases/<phase>.md` and set `phase` in the ledger. When idea or recipe lacks a fact, follow `../research/SKILL.md` from this skill's real directory. Before you start any worker, read [`models.md`](models.md).

When you write a test command, in a check or a worker spec, write it **scoped**: at most the test files that reach the code the dish changes, directly or through its callers. Find them by a search for callers; go wider only when that search is unreliable, and record the reason in the ledger events. Have the command print progress as it runs.

When a phase ends, run its **hooks**: each `after <phase>` entry under `## Hooks` in an overlay that applies, in listed order. Read the file the entry names, follow it with the entry's note, and record the result in the ledger events. Then hand off the dish if this is its handoff point (step 3), close it after review (step 4), or enter the next phase.

A dish has two **gates**: the brief and the recipe. The user approves the brief; the recipe gate waits for the user only on a gap (`phases/recipe.md`, step 5). Before you show a gate, test for a split; at the gate, record its date in the ledger and correct the size (`phases/size.md`, steps 3 and 2). Between gates, run to completion. Also stop for a destructive or production action, for a recipe deviation, and for a second return from taste (`phases/taste.md`, step 6). Where a gate or a stop asks the user to choose between options, word the question as step 2 of `../idea/SKILL.md` words one: a background with a concrete example as visible text before the call, and one short question in the call. An ask for approval keeps the form that its step gives it.

In every phase a **fact** is yours to find, as step 3 of `../idea/SKILL.md` says: why a run failed, whether a job has passed since the fix, who holds an account. Before a question or a stop rests on a fact, read the sources you can reach that could hold it, such as the log of the run, the history of the job or the team's docs, until one answers it or none is left. Give the answer in the question or the report. Where the question or the stop still rests on a fact that no source answered, ask for that fact and name the sources you read.

Only the user's answer settles what a phase asks the user: a decision of the idea phase, a gate, a stop. That holds where another agent carries the question to the user, such as the meal agent or the coordinator of a dispatch. While such a question waits, a message without the user's answer to it settles nothing, such as a notice that the agent you asked stopped and that you decide yourself: record it in the ledger events and keep waiting.

The phases of the size run in full and in order, each by its own steps, also when the ask or the opener (step 3) sets stages or stop points of its own. Map each one onto the phases: a stage is part of the phase that does its work, so a stage that analyzes or plans is the idea phase, which puts each open decision to the user in its interview before it writes the brief; a stop point waits at the first gate after that work, or, where no gate follows, as a stop that asks the user as a gate does; a pull request waits for the close (step 4).

A **pending run** is work that the dish started or joined in another system and now waits on: a deploy, a CI job, a place in a queue. The wait is yours. Poll the status of that one run until it finishes or stops for an input: in a background process whose exit wakes you, where your runtime has one, or else in your turn. Tell the user the result. After a success, go on with the step that waited, such as the live checks. A run that stops for an input of the user is a wait for the user.

A **deploy unit** changes production: a push, a deploy, a migration there. A dish that has one runs saute and taste twice:

1. **Code saute**: every other unit, until each is `pass` with an evidence file and all work is on one branch. It ends no phase: run no hook.
2. **Code taste**: set `phase: taste`; taste runs the diff review and every check that neither deploys nor needs the deployed system. When it is done, record `code taste passed <commit>` in the ledger events and set `phase: saute`. It ends no phase: run no hook and no review.
3. **Deploy saute**: the deploy ships commits, not the working tree, and only what the code taste passed. Run `deploy-check.sh <dish>/ledger.md` in the worktree that deploys, before you ask for approval of a deploy action and again right before you run it; the script is in this skill's real directory. On exit 1 it prints work that was not tasted: a file with an edit that no commit holds, or a commit after the tasted one, such as a fix that a reviewer asked for, a merge or a renamed file. Sort what it prints:
   - An uncommitted edit to a file that no unit changed is no part of the dish: it stays as it is and counts for nothing.
   - An uncommitted edit to a file that a unit changed is the dish's, whoever made it. That edit, a commit of the dish, or a commit of others that changes a file that a unit changed, was not tasted: commit only the dish's edits, reopen in the ledger the code units that the work touches, and start again at 1.
   - Any other commit of others that a merge or a rebase brought in: reopen no unit. Run the check of every code unit on the new head; when each passes, record `code taste passed <commit>` for it and run the script again.

   On any exit but 0 and 1, stop and tell the user. Ask for approval of the exact deploy action when the first run leaves nothing to commit, reopen or check; build the deploy units when the run after the approval leaves nothing either. Saute is then done.
4. **Live taste**: the **live checks**, those that need the deployed system. Taste is then done, with the checks of both passes in its table. A live failure that needs changed code reopens the deploy units: start again at 1.

On resume, `phase: taste` with a deploy unit not `pass` is the code taste; `phase: saute` is the deploy saute only when the events hold `code taste passed` for the current commit.

## 3. Hand off to a dish worktree

Each dish is built in its own **dish worktree**, by a session there, so the main checkout keeps its branch and its tracked files. A session in the main checkout **hands off** the dish at its **handoff point**: the end of the size phase, for every size, so the idea phase runs in the dish worktree. A reopened dish whose worktree its opener removed (step 4) is at a handoff point again: its new worktree starts from the dish's branch, which the events name, in place of the current branch. A session in another worktree writes that worktree to the ledger at the handoff point and cooks the dish there. Any other dish of no meal in a later phase whose ledger names no worktree stays with the session that resumes it. A meal is handed off whole, to its meal agent: `meal.md`, step 2.

1. You are the **opener** of the worktree you are about to start. Write your Orca address to the `opener` line of the ledger first, where the dish's agent reads it at its start. This command prints the address; copy its whole line:

   ```bash
   echo "${ORCA_TERMINAL_HANDLE:-orca_session_id:$ORCA_AGENT_SESSION_ID}"
   ```

2. Start the worktree and its agent from the current branch, on your own model and effort. Print the three first:

   ```bash
   git branch --show-current; echo "$PI_PROVIDER/$PI_MODEL $PI_REASONING_LEVEL"
   ```

   Then write them out in the command, which names `pi` ([`models.md`](models.md), "Start a worker"):

   ```bash
   orca worktree create --name <slug> --base-branch <branch> \
     --agent pi --model <model> --effort <effort> \
     --prompt "Read <this skill's real directory>/SKILL.md and follow it. Ask: continue the dish <slug>." --json
   ```

3. Write the worktree `path` of the reply to the `worktree` line of the ledger, and record the handoff and `$PI_SESSION_FILE` in the events.
4. Tell the user in one line which worktree continues the dish, then end your turn. The dish's report wakes you when it closes (step 4).

If the command fails, set the `opener` line back to `none`, show the error and stop.

## 4. Close a dish

After review and its hooks, the dish closes:

1. Remove every worktree that the dish started, except the dish worktree.
2. When the ask, the opener or a rule of the repo wants a **pull request**, open it now from the dish's branch, with its text in a file of the tmp folder, and record its link in the ledger events. This is its only point: taste has passed. A dish of a meal opens none; its branch goes to the meal branch.
3. Report to the opener that the ledger names. Write the closing line of review, the dish's branch, the state of each check in `taste.md` and the link of any pull request to a file in the tmp folder, and send that file:

   ```bash
   orca orchestration send --to <opener> --subject "dish <slug> is done" --body-file <file> --json
   ```

   The opener of a dish of a meal is the meal agent. When the ledger names no opener, or Orca refuses the message, the dish worktree stays: tell the user.
4. Delete the tmp folder, then end your turn.

The opener removes the dish worktree. As the opener, when the report reaches you, run `orca worktree rm --worktree path:<worktree> --json`, which keeps the branch. Then set the `worktree` line of the ledger to `none`, record the removal and the branch in the events, and tell the user the closing line and the branch that holds the work. When Orca refuses, the worktree holds work that no commit has: show the user the error, and leave the worktree and the ledger as they are.

## Ledger template

```markdown
# <slug>
ask: <one line>
meal: <meal|none>
worktree: <path|none>
opener: <Orca address|none>
phase: <phase, or done>
size: <size>, <five answers>
size changes: <from> -> <to>, <reason>
overlays: <directory>, <each overlay that applies|none applies|missing>
gates: brief <open|date>, recipe <open|date>

| unit | check | parallel | status | fails | evidence |
|---|---|---|---|---|---|

events:
- <decision after a gate, deviation, return from taste, user correction, slow lookup, blocked access>
```
