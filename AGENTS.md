# jstack repo

Before you edit `skills/` or this file, read `skills/writing-for-agents/SKILL.md` and its `SKILL-MECHANICS.md`. Check every changed line against them before you report.

- `README.md`: layout, private overlays and install links.
- `SOURCES.md`: update a phase's row when the phase gains or drops a mechanism.
- A change to `skills/` gets a row in `SCENARIOS.md` and a behaviour case in `tests/behaviour/cases/`, proved as `skills/improve/SKILL.md` proves a change to a file in `skills/`. Before you call a case passing, read the agent's reply of one passing run, which `KEEP=1` keeps, against the row's expected result; tighten an assert that the reply passes and the row does not. Ask Jerry to commit only after the case passes.
