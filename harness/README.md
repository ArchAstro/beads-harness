# Harness: parallel agent work with beads

Several agent workers build one project at the same time. Beads (`bd`) holds
the work graph: one bead per unit of work, with dependencies. The orchestrator
(the main agent session) starts a worker per ready bead, lands each bead when
it closes, and starts whatever that made ready.

One command does everything: `harness/bh` (`harness/bh --help`).

| File | What |
| --- | --- |
| `config.toml` | Which branch beads work against, how they land (commit, push, pull request), gates, the loop, measures, epics. |
| `CONTRACTS.md` | The seams: ownership, conventions, package APIs, shared protocols. Workers read it first. |
| `GOAL.md` | What the run is for and when it is done. Read when the queue runs dry. |
| `beads/NN-name.md` | One spec per bead: `Owns:`, `Deps:`, `Verify:`, what to build, how to prove it. `_*.md` are templates. |
| `worker.md` | The prompt each worker gets; `bh start NAME` fills it in. Add project rules at its end. |
| `env.sh` | What every shell sources first (toolchain paths, no interactive prompts). |
| `journal.md` | Written by `bh`: what started, landed, was filed or blocked. Read its tail at the start of a session. |
| `ids.json`, `measures.json` | Written by `bh`: bead ids, recorded measures. |

## The loop

1. `harness/bh status`: what to land, what is ready, what waits for the person.
2. `harness/bh start NAME` for every ready bead; give each output to a new
   worker, all in parallel.
3. When a worker reports: `harness/bh land NAME`. It checks ownership, runs
   the spec's `Verify:` commands and the gates, then commits, merges, pushes
   or opens a pull request as `config.toml` says. A bead counts for its
   dependents only once it has landed.
4. Queue empty: `harness/bh scout`, file the next beads with `harness/bh file`,
   or `harness/bh ship` when the goal is met.

## Where beads land

`harness/bh config NAME` says what a bead resolves to.

| You want | `config.toml` |
| --- | --- |
| Commit each bead on the branch that is checked out | the defaults |
| Also push after each bead | `[git] land = "push"` |
| Everything on a feature branch, one pull request at the end | `[git] base = "feature/x"`, `land = "push"`, `pr = true`, then `bh ship` |
| A pull request per bead | `[git] land = "pr"` (or `Land: pr` in one spec) |
| One epic on its own feature branch | `[epic.x] base = "feature/x"`, `land = "push"`; specs say `Epic: x` |
| Each worker in its own worktree | `[git] isolation = "worktree"` |

Rules that keep it reliable:

- Wave 1 is an interface bead (compiling seams) and a walking skeleton.
- Every spec has a `Verify:` command and says how to prove the hard case.
- Shared files (manifests, lockfiles, schemas) belong to the orchestrator.
- Settle product decisions before wave 1; park later ones with `bh block`.
- Never chain commit, merge and push by hand: `bh land` stops at the first
  failure and can be run again.
