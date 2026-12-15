# Size

Choose the dish's size, and with it the phases that follow.

## 1. Answer the signals

Answer five signals from the ask and a short repo look. Read files yourself; start no worker.

| Signal | Question |
|---|---|
| Done-check | Can I write the passing check now, with no open decision? |
| Units | Is the work one unit, or several that can run apart? |
| Reach | Does it change a public interface, or more than one module or repo? |
| Risk | Does it change a shared or production environment, or data that cannot be restored? |
| Shape | Is there more than one reasonable design, or a fact to research? |

- **trivial**: Done-check clear, one unit, no Reach, no Risk. Phases: saute, taste, review.
- **large**: wide Reach, Risk, or open Shape. Phases: idea, recipe, saute, taste, review.
- **standard**: everything else. Phases: idea, recipe, saute, taste, review.

Where the change touches a shared or production environment, answer Risk from the **target**: the resources there that the dish changes, or the environment when the dish changes all of it. Who uses or relies on the target today decides it, as the ask, the saved facts and the repo's instructions say; something relies on the target when a wrong value of the target changes how that thing runs. A target that nobody uses or relies on, not yet or no longer, is no Risk when the dish's change to it loses nothing that anyone needs: the target holds no such data, or the change can be undone, as by a soft delete, a backup or a rebuild from code. Where no source says who uses or relies on the target, answer yes, and name that open fact in the line to the user.

Write the size and the five answers to the ledger and tell the user both in one line. The user may override. Then test for a split (step 3). A dish that stays one dish is then at its handoff point (`../SKILL.md`, step 3); the first phase of that size runs after it.

## 2. Correct the size

Each gate answers signals again: the brief gate Shape and Risk, the recipe gate Reach. During saute the size only goes up; only the user lowers it. Record each change in the ledger.

## 3. Test for a split

Size answers how hard the work is. A **split** into several dishes answers how much of it there is.

At each gate, and when the user says the dish is too big, sort the brief's done-checks into **parts**. A part can be built, tasted and shipped without the others, or after another has shipped; done-checks that share a unit are one part. The dish holds several dishes when two or more parts would each be standard or large as a dish of its own (step 1).

When it does, show the dishes you would cut, each with its done-checks, and recommend the split. A part that would be trivial joins one of them. The user decides; record the answer in the ledger events. A no stands until the parts change. On a yes, follow step 1 of [`../meal.md`](../meal.md). When it does not, write the result of the test to the ledger events and say nothing of it to the user.

Run the same test at the end of step 1, with the outcomes that the ask names in place of the done-checks. There, show each part in one line and recommend a **meal**; an ask that the user calls a meal is the yes.
