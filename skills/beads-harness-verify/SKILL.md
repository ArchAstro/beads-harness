---
name: beads-harness-verify
description: Use when a worker in a beads harness reports a bead done, before you start the beads that depend on it ("verify the bead", "check the worker's work", or as step 3 of beads-harness-run). Re-runs the bead's proof yourself, checks it stayed inside its paths, reads its deviations, and commits only its files.
---

# Verify a closed bead

A worker's report is a claim. Check it before anything depends on it.

1. **Re-run the proof.** Run the spec's commands yourself: tests with the
   race detector or equivalent, typecheck and build for UI beads. A pass you
   did not see is not a pass.
2. **Check the scope.** `harness/check-ownership <name>`. A file outside
   the bead's paths needs a reason: accept it (and say so in the commit), or
   move the change to the owning bead.
3. **Read the deviations.** For each name, field, or behavior that differs
   from the spec or `CONTRACTS.md`: update `CONTRACTS.md`, and pass it to the
   dependent beads (a note on each, or a message to running workers).
4. **Spot-check the hard case.** Pick the guarantee the bead exists for and
   check that a test covers it. When it matters (concurrency, CAS,
   authorization), break the guard yourself for a moment and confirm a test
   fails. Then restore it.
5. **Check the whole build.** Run the full test suite, not only the bead's
   package; a new bead can break a closed one.
6. **Commit.** `harness/commit-bead <name>`. It adds only the bead's paths
   and uses the close reason as the message.
7. **Record gaps.** Gaps the worker listed go to `beads-harness-follow-ups`
   or a note for the integration bead.

If a check fails, do not close the loop: send the failure to the worker
(`SendMessage`) or reopen the bead (`bd reopen <id>`) with the evidence.
