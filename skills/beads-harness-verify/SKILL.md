---
name: beads-harness-verify
description: Use when a worker in a beads harness reports a bead done, before anything depends on it ("verify the bead", "land the bead", "check the worker's work", or step 3 of beads-harness-run). Reads the bead's deviations, spot-checks its hard case, then runs `harness/bh land`, which checks ownership, re-runs the spec's Verify commands and the gates, and commits, merges, pushes or opens the pull request as configured.
---

# Verify and land a closed bead

A worker's report is a claim. Check it before anything depends on it.

1. **Read the close reason** (`bd show "$(harness/bh id NAME)"`). For each
   name, field, or behavior that differs from the spec or `CONTRACTS.md`:
   update `CONTRACTS.md` and pass it to the dependent beads (a note on each,
   a message to running workers).
2. **Spot-check the hard case.** Pick the guarantee the bead exists for and
   check a test covers it. When it matters (concurrency, compare-and-swap,
   authorization), break the guard yourself for a moment, see a test fail,
   and restore it.
3. **Land it:** `harness/bh land NAME`. In order, stopping at the first
   failure:
   - files changed outside the bead's `Owns:` paths (in a shared checkout,
     files another unlanded bead owns are not counted);
   - the spec's `Verify:` commands, in the bead's workdir;
   - the gates in `config.toml` (`[gates] check`), on the base branch with
     the bead merged;
   - ratcheted measures: a bead that makes one worse is refused;
   - then the commit, merge, push or pull request, and the journal entry.
4. **When it refuses:**
   - A file outside its paths: accept it with `--also PATH` (it goes in the
     bead's commit), or move the change to the owning bead.
   - A failing command: send the output to the worker (`SendMessage`), or
     `bd reopen <id>` with the evidence. Do not weaken the check.
   - A measure got worse for a reason you accept:
     `--accept "<reason>"`; the reason is journaled.
   - A spec with no `Verify:` line: run its `Prove:` section by hand, add
     the command to the spec as `Verify:`, then land.
5. **Leftovers.** If the close reason has a `Left:` paragraph, it shows up
   in `harness/bh scout`. Handle it with `beads-harness-follow-ups` at the
   next quiet moment, not now.

`harness/bh verify NAME` runs the checks without landing.
