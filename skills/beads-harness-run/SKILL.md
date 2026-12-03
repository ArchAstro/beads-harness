---
name: beads-harness-run
description: Use when you orchestrate a seeded beads harness ("run the harness", "start the waves", "keep the workers going", "build it with beads"). Starts one worker per ready bead in parallel, verifies and commits each bead as it closes, keeps CONTRACTS.md and running workers in step when a seam changes, and repeats until no bead is open. Needs beads-harness-plan to have seeded the graph.
---

# Run the harness

You are the orchestrator. You do not build components; you start workers,
check their work, fix seams, and commit.

## The loop

1. `harness/status`. Every ready bead gets a worker now, in one message, in
   parallel.
2. Worker prompt: `harness/worker.md` with `{{BEAD_ID}}` and `{{BEAD_NAME}}`
   filled in, plus a short "key facts" paragraph: the deviations named in the
   close reasons of the beads it depends on, and anything learned since the
   spec was written. Do not make the worker discover them.
3. Workers run in the background. Do not poll them. When one reports, run
   `beads-harness-verify` on its bead.
4. After each verified bead, `harness/status` again and start whatever became
   ready. Do not wait for the whole wave.
5. Tell the person after each wave what closed, what you re-ran, and what
   started. One short table.

## When a seam changes

Workers change seams: a name already taken, a field a protocol lacks, a
response shape nobody wrote down. When a report or note names one:

1. Decide the seam. Update `CONTRACTS.md` (and the interface code if it is
   yours) in the same minute.
2. Send the change to every running worker it affects (`SendMessage` to the
   worker) and add it as a note on beads that have not started
   (`bd note <id> "..."`).
3. If a closed bead must change, fix it yourself when the change is small,
   with that package's tests. Otherwise open a follow-up bead.

## Shared files

Only you edit dependency manifests, lockfiles, schemas, and generated code.
When a worker asks for a dependency, add it at once, check the build, and
tell that worker. Pin versions to what the target platform uses.

## When the person changes the product mid-run

Stop starting new beads that touch the concept. Make the change across the
code yourself in one pass (schema, storage, service, API, tools, tests, demo)
while running workers are told what changes and when. Update the plan
documents and `CONTRACTS.md`. Then continue.

## Ending

- All beads closed and verified, `harness/check` passes, the demo passes and
  its negative control fails as expected.
- Every process and browser you or a worker started is stopped. Check with
  `ps` for servers, dev servers, and browser bridges.
- Turn the open gaps from close reasons into beads with
  `beads-harness-follow-ups`, or list them for the person.
