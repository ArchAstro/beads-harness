---
name: beads-harness-loop
description: Use when a beads harness should keep itself going by filing its own next work ("keep going on your own", "self-filing", "continuous mode", "don't stop when the beads run out", "run it overnight", "work toward the goal until it's done"), or when beads-harness-run finds the queue empty and config.toml has `[loop] continuous = true`. Sets up GOAL.md, measures and a budget, then, each time the queue runs dry, scouts for the next most valuable work, files it as beads, and continues until the goal is met, the budget is spent, or only the person's answers are missing.
---

# The self-filing loop

A run that stops when its first plan is done leaves the goal half met. In
continuous mode the orchestrator plans the next beads itself, from evidence:
what landed beads left behind, and numbers that say how far the goal is.

## Set up (once, with the person)

1. `harness/GOAL.md`: the goal, **Done when** as something a command can
   check, where new beads come from, and what may not be filed without the
   person. Ask them for whatever is missing; this is the one place the loop
   gets its direction.
2. Measures in `harness/config.toml`. A measure is a command whose last
   line ends in a number: tests passing, conformance rate, benchmark time,
   open TODO count, pages that render.

   ```toml
   [measure.conformance]
   cmd = "make -s conformance-rate"
   better = "up"
   target = 97
   ratchet = true   # bh land refuses a bead that makes it worse
   ```

   `harness/bh measure --record` stores the starting values. A goal with no
   measure still works, but the loop then runs on leftovers and judgment
   and ends at its budget.
3. `[loop] continuous = true`, and a budget: `max_filed` (self-filed beads
   before stopping to report) and `max_open`.
4. Keep the session alive across quiet periods and restarts: the person
   runs `/loop run the beads harness` (or you schedule a wakeup). Every
   wake-up starts with `harness/bh status` and `harness/bh journal 30`, so a
   fresh session picks up where the last one stopped.

## Each time the queue runs dry

1. `harness/bh scout`. Read all of it: goal, measures against targets,
   leftovers, the budget.
2. Stop if any of these holds, and report (what landed, the measures before
   and after, what is left, what you need):
   - **Done when** is met. Then `beads-harness-run` Ending: ship.
   - The budget is spent (`bh file` refuses). The person raises
     `max_filed` to continue.
   - Everything left needs the person (blocked beads, or items on
     GOAL.md's "may not be filed" list).
3. Otherwise pick the next beads, in GOAL.md's order. Prefer the largest
   measured gap, by cause: measure, table the failures by cause, and file a
   bead for the cause that gains the most, not one bead per symptom. File
   one to four beads; a short queue re-planned often beats a long one
   planned once.
4. Each self-filed bead is a full spec, like any planned one
   (`beads-harness-follow-ups` step 5): `Owns:` disjoint from other open
   beads, a `Verify:` command, the hard case, the numbers it starts from
   ("suite X at 82%, these 14 tests fail for cause Y") and the number it
   must reach. `--from` names the bead or measure it came from.
5. `harness/bh scout --mark`, then back to the `beads-harness-run` loop.

## Rules

- Evidence first: a self-filed bead cites a leftover, a failing command, or
  a measure. "Improve X" with no number is not a bead.
- Never file around the person: a product decision, a new dependency or
  cost, or anything GOAL.md reserves is parked with `harness/bh block` or
  listed in the report, while other work continues.
- Ratchet what you gain. Mark a measure `ratchet = true` once it matters,
  so later beads cannot quietly lose it. Accept a loss only with
  `--accept "<reason>"`.
- A bead that fails twice for the same cause is not retried a third time:
  journal what was tried, split it or block it.
- Report at each stop and every few landings: the status line, measures
  then and now, beads filed and why.
