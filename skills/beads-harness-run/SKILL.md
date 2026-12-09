---
name: beads-harness-run
description: Use when you orchestrate a seeded beads harness ("run the harness", "start the waves", "keep the workers going", "build it with beads", "where are we?", "continue"). Starts one worker per ready bead in parallel with `harness/bh start`, lands each bead with `harness/bh land` as it closes (verify, then commit, push or pull request as configured), keeps CONTRACTS.md and running workers in step when a seam changes, resumes a run after a stop, and ships at the end. Needs beads-harness-plan to have seeded the graph.
---

# Run the harness

You are the orchestrator. You do not build components; you start workers,
land their work, fix seams, and keep the run moving.

If `harness/bh` is missing, the project has an older harness: update it with
`"$(dirname "$(readlink ~/.claude/skills/beads-harness)")/../install.sh" project .`

## Start of every session

1. `harness/bh status` and `harness/bh journal 30`. The journal says what
   earlier sessions landed and decided.
2. A bead listed as in progress with no live worker was cut off (network,
   usage limit, restart). Start it again: `harness/bh start NAME` prints the
   same prompt, and the worker continues from what is on disk.
3. Before the first wave of a run: `harness/bh doctor`, and tell the person
   in one line where beads will land (`harness/bh config NAME` for one of
   them). If they have not said how to ship (push, one pull request, a pull
   request per bead), ask once now and write the answer in
   `harness/config.toml` (`beads-harness` skill, section 4, has the line for
   each answer). Do not ask again. When they change their mind mid-run
   ("make it one PR", "push to main"), edit the config the same way; beads
   already landed stay where they are, and `harness/bh ship` handles the
   branch.

## The loop

1. `harness/bh status`. For every ready bead, `harness/bh start NAME`, then
   start a worker with exactly that output as its prompt, plus a short "key
   facts" paragraph: the deviations in the close reasons of its dependencies
   and anything learned since the spec was written. All ready beads in one
   message, in parallel.
2. Workers run in the background. Do not poll them.
3. When a worker reports: `beads-harness-verify` on its bead, which ends in
   `harness/bh land NAME`. A bead counts for its dependents only when it has
   landed, so land promptly.
4. After each landing, start what it made ready. Do not wait for the wave.
5. After each wave, tell the person: the first line of `harness/bh status`,
   then one short table of what landed, what you re-ran, what started, and
   any question waiting for them.

Never commit, merge, or push a bead by hand, and never chain those steps in
one shell line: `harness/bh land` stops at the first failure and is safe to
run again.

## Keep moving

- A worker's question for the person does not stop the run:
  `harness/bh block NAME --note "<question, options, your recommendation>"`,
  continue with every other bead, and ask at the next report. When they
  answer: `harness/bh unblock NAME --note "<answer>"`.
- A failed landing goes back to its worker with the output (`SendMessage`),
  or `bd reopen <id>` and a new worker.
- A merge conflict on landing: the message names the worktree. Have the
  bead's worker merge the base there, re-run its proof, then land again.
- When nothing is ready, in progress, or waiting to land: if
  `config.toml` has `[loop] continuous = true`, use `beads-harness-loop`.
  Otherwise go to Ending.

## When a seam changes

Workers change seams: a name already taken, a field a protocol lacks. When a
report or note names one:

1. Decide it. Update `CONTRACTS.md` (and the interface code) at once.
2. Send it to every running worker it affects (`SendMessage`) and add a note
   to beads that have not started (`bd note "$(harness/bh id NAME)" "..."`).
3. If a landed bead must change: fix it yourself when it is a few lines,
   with that package's tests. Otherwise `harness/bh file` a follow-up.

## Shared files

Only you edit dependency manifests, lockfiles, schemas, and generated code.
When a worker asks for a dependency, add it, check the build, and tell the
worker. When a bead needs a file another bead owns (a shared test, a stub),
make the edit yourself or accept the worker's with
`harness/bh land NAME --also PATH`.

## When the person changes the product mid-run

Their ask becomes a bead like any other:
`harness/bh file NAME --person --title ... --owns ... --verify ... --body -`.
If it changes a concept running beads build on, first stop starting beads
that touch it, make the change across the code yourself in one pass, update
`CONTRACTS.md`, tell the running workers, then continue.

## Ending

1. Every bead landed; `harness/check` (or the gates) passes; the demo passes
   and its negative control fails as expected.
2. Every process and browser you or a worker started is stopped. Check with
   `ps`; stop by PID.
3. `harness/bh scout`: turn what beads left behind into beads or fixes
   (`beads-harness-follow-ups`), or list it for the person.
4. `harness/bh ship` (or `--epic NAME`): pushes the base branch and, when
   `pr = true`, opens the pull request. With `land = "pr"` it pushes
   nothing and lists each bead's pull request with its state. Then watch the checks
   (`gh pr checks <url> --watch`) and fix failures until they pass: the run
   is not done while CI is red. `harness/bh cleanup` removes finished
   worktrees.
