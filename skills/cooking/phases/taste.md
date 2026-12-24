# Taste

Prove each done-check on the real surface. Every check ends in one of three states: **pass**, **fail**, or **not-run**.

## 1. Choose the verifier

| Size | Verifier |
|---|---|
| trivial | the builder already ran the check; go to step 5 |
| standard | a fresh `verifier` worker |
| large, or any judgement check | a `judge` worker |

The verifier receives the recipe, the diff and the brief's done-checks, without the builder's reports.

Where you may not start that worker, because your task forbids helper workers or a permission check denies the start, taste stops. Ask the user to choose: allow the start, or accept by name a taste that the builder runs. Until the user has chosen one of the two, start no worker and run no check of taste yourself; a start that is denied again is the same stop.

## 2. Find the drive script

Use `.cookbook/taste/<surface>.md` if it exists. If the surface will be checked again and has no drive script, the verifier writes one from the repo:

- **Launch**: the exact command, and the sign that the app is usable.
- **Doctor**: one read-only check that the instance is worth driving.
- **Drive**: real commands and stable handles from this repo.
- **Evidence**: what to capture and where.
- **Cleanup**: stop only what the run started; keep the evidence.

A drive script counts only after one full run of it.

## 3. Run the checks

The verifier's loop, for each done-check and each unit check:

1. Start from a clean state: a fresh checkout or a rebuilt artifact.
2. Run the check through the real user path. Capture the action, the resulting state and the side effects.
3. Save the raw output to `<dish>/evidence/<check>-taste.txt`.
4. Record the state. A check that was skipped, was unavailable, or could not fail is **not-run**, with the reason.

Verification is **read-only**. A check that must change a shared environment is **not-run**, with its exact command, until the user approves it.

When a check fails, suspect the method of observation before the system.

## 4. Review the diff

The verifier then reads the diff and the code it touches: the tests, and every caller of a changed function or signature. It looks for a defect that no check covers, in this order: correct, safe, holds under load, tested, fast, lean. It finds the expected load in the repo and states which load it assumed.

A **finding** names its case: this input or situation gives this wrong result. No case, no finding. A finding is a defect of the dish: the diff creates it or opens the path to it, and the recipe does not list its case under `Out of scope`. A finding is `must-fix` when it is a security hole, data loss, a break at the expected load, or a bug that normal use of the product meets; every other finding is a `suggestion`. Save the findings to `<dish>/evidence/review.txt`.

A case is **rare** when normal use meets it seldom or never: it needs a hand-made record, a one-off import of bad data, steps that users seldom take in that order, or timing that the expected load seldom reaches. Normal use **meets** a case only when the wrong result shows: on a screen, in a message, in a total, or in a later action of the product. A path that every use takes and that gives the wrong result in one use of a thousand is met in one use of a thousand. The verifier decides this from evidence before it writes a finding, and each finding carries that evidence in a `Met:` line: how often the expected load meets the case. Where the real data it can read could hold the case, the evidence is the count of the case there. Where only the dish's new code can create the case, a count of zero proves nothing and the path decides: the line says how often normal use takes each step of the path and how often the last step then gives the wrong result, or how often the load puts the events of a timing case in one window. A rare case is a finding only as a security hole or data loss: the loss of a record, or of a value that a user entered or that the product shows.

Two headings at the end of `review.txt` hold what is no finding, one line each with its evidence:

- `Rare, not reported:` a rare case that is no security hole and no data loss. It is closed: `taste.md` and the user get the findings only.
- `Before the dish:` any other defect that the code held before the diff, on a path the diff did not open. It is a notice (step 6).

## 5. Read the raw output

Read each evidence file yourself; the verifier's summary only points to it. Hold each `must-fix` against step 4: one that its rules put under a heading moves there in `review.txt`. Then write `<dish>/taste.md`, with the findings and the `Before the dish:` lines below the table:

```markdown
| check | state | evidence | reason |
```

## 6. Close

- **fail** or **must-fix**: return the unit to saute. It counts as a failure of that unit. Record the event.
- **Second return**: when the events already hold a return from taste, ask the user before you return anything. Show each `fail` and `must-fix` as its case; for each they choose to fix it, accept it by name, revert its unit or move it to a new dish. Record the choices in the events and in `taste.md`; one they accept, revert or move is closed. Return to saute only what they chose to fix.
- **suggestion**: fix each **settled** one without a question. A suggestion is settled when its fix passes three tests:
  - **decided**: the brief, the recipe, a rule of the repo or the code beside it gives the fix one result, so that two builders would write the same change;
  - **inside**: it changes only code that the diff added or changed, and the tests of that code;
  - **free**: it needs none of the stops of `../SKILL.md`, step 2.

  Add a unit for each settled suggestion to the ledger, with a check that fails now, and return it to saute with the `fail` and `must-fix` units of the round. Every other suggestion is a **notice**: the report shows it to the user, and the dish goes on. In `taste.md`, write `settled` on the line of each suggestion, or the test it fails.
- **Polish**: a return that holds only settled suggestions is a **polish return**. Record it by that name: it is no return from taste, so the second return neither counts it nor stops it. The round after it is a **polish round**: the verifier tastes only the commits of that return, with the checks of their units, and each suggestion of that round is a notice.
- **Before the dish**: each line is a notice. One the user wants fixed becomes a new dish; this dish builds no fix for it.
- **not-run**: show the user the command. They approve the run, or accept the gap by name.
- Taste is done when no `fail`, `must-fix` or settled suggestion is open, and each `not-run` is run or accepted.

Report the table to the user, with each notice as its case, then run review; after a code taste, return to saute instead (`../SKILL.md`, step 2).
