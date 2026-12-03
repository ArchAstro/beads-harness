# beads-harness

A harness for building one project with several AI agent workers at the same
time, in one checkout, with [beads](https://github.com/gastownhall/beads)
(`bd`) holding the work graph. The orchestrator agent starts one worker per
ready bead, verifies each bead when it closes, commits it, and starts the next
wave.

It comes from building a Go service and a React app with 26 beads in about
eight waves. What made the results reliable was not the queue: it was specs
that say how to prove each bead (including breaking the code once to show a
test fails), an orchestrator that re-runs every proof, and an end-to-end demo
with a negative control.

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/ArchAstro/beads-harness/main/install.sh | sh
```

This clones the repo into `~/.beads-harness` (set `BEADS_HARNESS_HOME` to
change it), installs `bd` through Homebrew when it is missing, and links the
skills into `~/.claude/skills`. Run it again to update. From a clone,
`./install.sh` does the same with that clone.

Or give your agent `skills/beads-harness/SKILL.md` and ask it to install the
harness: that skill bootstraps the machine and says which skill handles each
step after it.

## Quick start

In your project, ask your agent, one step at a time:

1. "Set up the beads harness here." (`beads-harness-bootstrap`: copies
   `harness/`, runs `bd init`, removes its side effects, checks the scripts.)
2. "Bead out <the goal or design doc>." (`beads-harness-plan`: settles the
   decisions that cross beads, writes `harness/CONTRACTS.md` and one spec per
   bead in `harness/beads/`, resolves dependencies, seeds the graph.)
3. "Run the harness." (`beads-harness-run`: starts a worker per ready bead,
   verifies and commits each one as it closes, and keeps going until no bead
   is open.)
4. "Bead out the gaps." (`beads-harness-follow-ups`, when the run leaves
   loose ends.)

## How a run works

```text
plan                     run (repeats until no bead is open)
----                     -----------------------------------
decisions settled        harness/status ── ready beads
CONTRACTS.md                  │
01-interfaces  ──┐            ├── worker per bead, in parallel (worker.md)
02-skeleton      ├─ seed      │        claim, build in Owns: paths, prove, close
NN-components    │            │
NN-integration ──┘            └── on each close: verify
                                     re-run the proof, check-ownership,
                                     pass deviations on, commit-bead
```

A bead spec is a markdown file:

```markdown
# store: control plane on sqlite
Owns: `internal/store/`
Deps: 01-interfaces

Implement the store interface from internal/api/store.go on ...

Prove: `go test -race ./internal/store/...`, covering two writers creating
the same slug (exactly one wins). Break the uniqueness check once and show
the test fails.
```

## Scripts

| Command | What |
| --- | --- |
| `harness/seed` | Create beads from `harness/beads/*.md`. Run it again after adding specs; it adds only new ones. |
| `harness/status` | Ready, in-progress, and blocked beads. |
| `harness/check-ownership NAME` | Files changed outside the bead's `Owns:` paths (exit 1 if any). |
| `harness/commit-bead NAME` | Commit only the bead's paths, with its close reason as the message. |

Requirements: [beads](https://github.com/gastownhall/beads) (`bd`), git,
Python 3, and an agent that can run subagents in parallel (Claude Code).

## Contents

| Path | What |
| --- | --- |
| `harness/` | Copy into a project: scripts (`seed`, `status`, `check-ownership`, `commit-bead`), `CONTRACTS.md` and `worker.md` templates, bead spec templates. |
| `skills/beads-harness` | Start here: install on a machine, which skill to use when, the commands. |
| `skills/beads-harness-bootstrap` | Set up a project. |
| `skills/beads-harness-plan` | Decisions, contracts, interface and skeleton beads, specs with proof, seeding. |
| `skills/beads-harness-run` | The orchestrator loop. |
| `skills/beads-harness-worker` | The protocol for one worker. |
| `skills/beads-harness-verify` | Check and commit a closed bead. |
| `skills/beads-harness-follow-ups` | Turn gaps into beads or quick fixes. |

## Lessons built in

- Seams as code: wave 1 writes compiling interfaces, so contracts cannot
  drift the way prose does.
- A walking skeleton in wave 1, so integration gaps show up early.
- Disjoint ownership, checked by `check-ownership`, and one commit per bead.
- Shared manifests and schemas belong to the orchestrator; dependencies are
  resolved before the wave that needs them.
- Product decisions that cross beads are settled before wave 1.
- Every bead's proof is re-run by the orchestrator, not trusted.

## License

[MIT](LICENSE)
