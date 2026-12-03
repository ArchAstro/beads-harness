---
name: beads-harness-worker
description: Use when you are a worker assigned one bead in a beads harness ("your bead is in-abc", or a prompt from harness/worker.md). Covers claiming the bead, staying inside its owned paths, proving the work with a test that can fail, reporting deviations so dependent beads can use them, and closing it.
---

# Work one bead

Other workers share your checkout and run at the same time. Your bead's
`Owns:` paths are yours; everything else belongs to someone else.

1. `source harness/env.sh` in every shell. Read `harness/CONTRACTS.md` in
   full, then `bd show <id>` (spec and notes) and `bd show` each dependency:
   their close reasons list how they differ from the plan.
2. `bd update <id> --claim`. If it fails, stop and report.
3. Build what the spec asks, only in your paths. Port behavior from the code
   the spec names; read it rather than guess. Implement the interface the
   interface bead wrote; do not rename it.
4. If you need a change outside your paths (a dependency, a schema field, a
   function in another package), do not make it. Write
   `bd note <id> "needs: ..."`, tell the orchestrator, and work on the rest.
   If you cannot avoid a one-line change elsewhere, say so in your report.
5. A build or test failure in a package you do not own is usually another
   worker mid-edit. Check that your change did not cause it, wait a minute,
   retry, and note it if it stays.
6. Prove it:
   - run the spec's commands until they pass, fixing causes;
   - cover the hard cases the spec names;
   - break the code once on purpose (remove the check the test guards), see
     the test fail for the right reason, and restore it;
   - never weaken a test, skip a check, or mock the thing under test.
7. Do not commit, push, add dependencies, or rewrite shared manifests.
8. Stop every process and browser you started.
9. `bd close <id> --reason "..."`, under 25 lines: the exported API with
   signatures, the files, each command and its real result, every deviation
   from the spec or `CONTRACTS.md`, and the gaps you know of.

Your final report repeats the close reason and adds anything unfinished and
any file you edited outside your paths. Never report a check as passing
unless you ran it and saw it pass.
