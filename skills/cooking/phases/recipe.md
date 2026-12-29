# Recipe

Turn the approved brief into `<dish>/recipe.md`: a shape, and ordered units that each carry a check.

## 1. Ground

Read every part of the system the change touches. If you cannot explain how a part works, run a `how` research question. If the change moves ownership or layering, run a `why` question on the present shape. Skip this step only for greenfield work.

## 2. Sketch

Write the caller's usage first, then derive the shape from it: types, signatures, module boundaries, resource layout. Leave bodies empty.

- **Two sketches**: a dish whose brief says the shape is contested, and a large dish whose Reach is wide or whose Shape is open, by the current answers in the ledger (`size.md`, step 2). Start sketcher A and sketcher B. Each receives only `brief.md` and the research notes, and sketches without seeing the other. Compare the two in a table, choose or merge, and record why under **Choice**. Where you may not start them, because your task forbids helper workers or a permission check denies a start, write one sketch yourself: the gate then waits on that gap (step 5).
- **One sketch**, which you write: every other dish, such as a standard dish or a large dish that only Risk makes large.

Revise a sketch that shows a **red flag**:

- A wide interface that hides little.
- One internal decision known to several modules.
- Modules split by execution order instead of by what they own.
- A layer that only forwards calls.
- Two writers of the same state.

## 3. Cut units

A **unit** is the smallest change that can be built, checked and committed alone. For each unit write:

- what changes;
- its **check**: a command and the expected result, or a named observation. Where the command selects or processes items (the tests a selector picks, the records a query checks, the files a linter reads), the expected result holds the count of them that the output must show, above zero;
- the units it depends on;
- `parallel: yes` only when its files overlap with no other parallel unit.

Keep checks **lean**. Attach each at the highest existing **seam** that shows the behaviour; add a seam only when none does. Reuse an existing test when one shows it. A new test lists its cases in the unit: one per behaviour in the brief's done-checks, plus one per risky failure path in a parser or security code. A unit that writes state, enqueues work, calls an external provider or handles a webhook also lists at least one failure or edge case in its check: a partial failure, a retry or re-entry, or another caller path. Where a call changes something in an **outside system** (a provider, a device, another service), the unit lists three cases for each such operation: the call takes effect and its answer is lost; the process stops after the call and before the unit stores its result; a second request reaches the same record before the first has stored the result of that call. Each of the three says what the next run and the user then find. A unit that reads a stored record and then writes it also lists one case for each of these that a request can reach: a second write that lands between its read and its write; the record in each lifecycle state that the unit does not name, such as open-ended or already handled; a request for the record from a caller who does not own it, also where the code refuses that request. A unit that lets a user edit a saved record also lists the edit that clears a saved value, and the edit that changes one field of a real record: each value that the user left as it was is then stored as it was read. Where one action of the user applies that one-field edit to several records, such as each later entry of a series or each row of a bulk action, its case holds records that differ in one value the user left as it was: each record keeps its own. A unit that adds or changes a form, or another screen that takes input, also lists one case that types into the rendered form or screen in its client, the browser or the app, and checks the saved result: a test that posts values straight to the server does not show what the client sends. A unit that writes a **script**, a run of commands that change a system outside the process (a shell script, a list of production commands), lists three more: an input that the script reads from that system is missing; one command fails; the run stops between two commands, by a kill or a dropped connection, with what the next run then finds. Its check runs each case with the real command, in its dry-run mode or on a scratch target: a stub passes input that the real command rejects.

A **judgement check** is a check whose verdict is an opinion: two readers of the same output can reach different verdicts, such as whether wording is clear or a design looks good. A check that every reader decides alike stays unmarked, also when only a person who looks can decide it, such as whether a page shows a photo. Mark each judgement check, and each check that changes a shared environment. A check that needs the deployed system is a **live check**: write it under `## Taste` with the unit it verifies, not as a unit.

When the brief lists terms under `## Terms` or marks a decision `ADR`, cut one **domain unit**. It writes each term to `GLOSSARY.md` at the repo root, and each marked decision to `docs/adr/<nnnn>-<name>.md` with its reason and the alternatives that the brief lists. An ADR that replaces an older one states what it replaces and why. The unit names each ADR to delete: the older one, and each ADR in `docs/adr/` that fails the three-part test in step 6 of `../../idea/SKILL.md`. It deletes each once a search finds no reference to its name. It follows the format of the files there and creates a file the repo lacks. Where `docs/adr/` holds no ADR, the file is a title and one paragraph that gives the context, the decision, the reason and each alternative the brief lists. Where `.gitattributes` lacks it, the unit adds `GLOSSARY.md merge=union`, so that dishes built in parallel both merge. Its check finds every term and every marked decision there. Both are committed with the dish. Where an overlay of the ledger keeps either out of the diff, it stays in the brief.

## 4. Write the recipe

```markdown
# Recipe: <slug>
## Problem
## Usage
## Shape
## Units
| id | change | check | depends on | parallel |
## Taste
- surface: <where a user meets this change>
- judgement checks: <ids>
- mutating checks: <ids, each with its exact command>
- live checks: <each with the unit it verifies>
## Out of scope
## Choice
```

Every done-check in the brief maps to a unit check. Name decisions and interfaces; file paths go stale. Use the terms in `GLOSSARY.md` at the repo root and in the brief's `## Terms`, and keep to the decisions in `docs/adr/` and in the brief.

## 5. Gate

The recipe is for agents: the user does not read it. The gate waits for the user only on a **gap** that needs their input:

- the two sketches differ in a design choice that is the user's to make;
- the recipe departs from the brief in scope, a decision or a done-check;
- the recipe marks a judgement check, and neither the brief nor the ledger events hold the user's answer on its opinion. A decision that leaves the work behind the check to the builder, such as its wording or its design, is that answer: the check stays a judgement check;
- a recipe that needs two sketchers comes from one sketch, because you may not start them. The user chooses: allow the start, and you then compare two sketches before the gate passes, or accept the one sketch by name;
- a check waits more than five minutes for a clock of the system, such as a scheduled job, a refresh interval or a log that lags. Recommend the fastest way to shorten the wait: a schedule moved forward, or a direct read of the state;
- a unit failed twice and saute returned here;
- the split test finds a critical split (`size.md`, step 3).

On a gap, show the gap and your recommendation, not the recipe, and wait for the answer. With no gap the gate **auto-passes**: write `recipe gate auto-passed` and the reason in the ledger events, and tell the user in one line. On either passage, record the gate's date and copy the units into the ledger.

A return from saute sets the gate to `open`. So does an objection from the user to the recipe, also after the gate's date: record the correction in the ledger events, revise the recipe and wait for approval.
