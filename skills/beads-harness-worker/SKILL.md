---
name: beads-harness-worker
description: Use when you are a worker assigned one bead in a beads harness ("your bead is in-abc", or a prompt from harness/worker.md or `harness/bh start`). Covers claiming the bead, staying inside its owned paths and its workdir, proving the work with a test that can fail, parking questions for the person, and closing with a report that ends in a Left: list.
---

# Work one bead

Your prompt names your bead, your workdir, and whether you share the
checkout. Your `Owns:` paths are yours; everything else is someone else's.

1. `cd` to your workdir and `source` the harness `env.sh` in every shell.
   Read `CONTRACTS.md` in full, then `bd show <id>` (spec and notes) and
   `bd show` each dependency: their close reasons list how they differ from
   the plan.
2. `bd update <id> --claim`. If the bead is already claimed and files exist,
   a worker before you was cut off: read what is there and continue.
3. Build what the spec asks, only in your paths. Port behavior from the code
   the spec names; read it, do not guess. Implement the interface the
   interface bead wrote; do not rename it.
4. A change outside your paths (a dependency, a schema field, a test another
   bead owns): do not make it. `bd note <id> "needs: ..."`, tell the
   orchestrator, work on the rest. If a one-line change elsewhere cannot be
   avoided, name the file in your report.
5. Git:
   - Shared checkout: never commit, stash, reset, or switch branches. A
     failure in a package you do not own is usually another worker mid-edit:
     check your change did not cause it, wait, retry, note it if it stays.
   - Own worktree: commit on your branch as you go. Never push, never switch
     branches.
6. Prove it:
   - run the spec's `Verify:` commands until they pass, fixing causes;
   - cover the hard cases the spec names;
   - break the code once on purpose, see the test fail for the right reason,
     restore it;
   - never weaken a test, skip a check, or mock the thing under test.
7. A question only the person can answer (a product decision, a cost):
   `harness/bh block NAME --note "<question, options, recommendation>"`,
   then stop and report. Do not guess.
8. Never write outside your workdir (nothing under the home directory).
   Stop every process and browser you started, by PID.
9. `bd close <id> --reason "..."`, under 25 lines: the exported API with
   signatures, the files, each command and its real result, every deviation
   from the spec or `CONTRACTS.md`. End with `Left:` and what is unfinished,
   found but out of scope, or worth a follow-up, or `Left: nothing`. The
   orchestrator files new beads from that list, so be specific: the file,
   the failing case, the number.

Your final report repeats the close reason and names any file you edited
outside your paths. Never report a check as passing unless you saw it pass.
