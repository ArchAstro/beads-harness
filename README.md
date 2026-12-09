# beads-harness

A harness for building one project with several AI agent workers at the same
time, with [beads](https://github.com/gastownhall/beads) (`bd`) holding the
work graph. The orchestrator agent starts one worker per ready bead, lands
each bead when it closes (its proof re-run, then a commit, a push, or a pull
request, as you configure), and starts what that made ready. In continuous
mode it also files its own next beads until a goal is met.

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
skills into `~/.claude/skills`. Run it again, or run
`~/.beads-harness/install.sh`, to update: both pull that clone first. From any
other clone, `./install.sh` installs that clone as it is. A project's copy
updates with `~/.beads-harness/install.sh project .`; `harness/bh doctor` says
when it is behind.

Or give your agent `skills/beads-harness/SKILL.md` and ask it to install the
harness: that skill bootstraps the machine and says which skill handles each
step after it.

## Quick start

In your project, ask your agent, one step at a time:

1. "Set up the beads harness here." (`beads-harness-bootstrap`: installs
   `harness/`, runs `bd init`, removes its side effects, checks the setup.)
2. "Bead out <the goal or design doc>." (`beads-harness-plan`: settles the
   decisions that cross beads, writes `harness/CONTRACTS.md` and one spec per
   bead in `harness/beads/`, resolves dependencies, seeds the graph.)
3. "Run the harness." (`beads-harness-run`: starts a worker per ready bead,
   lands each one as it closes, keeps going until none is open, then ships.)
4. "Bead out the gaps." (`beads-harness-follow-ups`, when the run leaves
   loose ends.)
5. "Keep going on your own until the goal is met." (`beads-harness-loop`:
   a goal, measures, and a budget; the orchestrator files its own beads.)

## How a run works

```text
plan                     run (repeats until nothing is open)
----                     -----------------------------------
decisions settled        bh status ── ready beads
config.toml (landing)         │
CONTRACTS.md                  ├── bh start NAME -> a worker per bead, in parallel
01-interfaces  ──┐            │        claim, build in Owns: paths, prove, close
02-skeleton      ├─ bh seed   │        with a report that ends in "Left: ..."
NN-components    │            │
NN-integration ──┘            ├── on each close: bh land NAME
                              │        ownership -> Verify: -> gates -> ratchet
                              │        -> commit | merge | push | pull request
                              │
                              └── queue empty: bh scout -> bh file (continuous)
                                               or bh ship (push, pull request)
```

A bead spec is a markdown file:

```markdown
# store: control plane on sqlite
Owns: `internal/store/`
Deps: 01-interfaces
Verify: `go test -race ./internal/store/...`

Implement the store interface from internal/api/store.go on ...

Prove: two writers creating the same slug (exactly one wins). Break the
uniqueness check once and show the test fails.
```

## Where the work lands

`harness/config.toml` decides, once, for the run, an epic, or one bead.

| You want | Set |
| --- | --- |
| A commit per bead on the checked-out branch (default) | nothing |
| Push after each bead | `[git] land = "push"` |
| A feature branch, one pull request at the end | `[git] base = "feature/x"`, `land = "push"`, `pr = true`; then `bh ship` |
| A pull request per bead | `[git] land = "pr"`, or `Land: pr` in one spec |
| One epic on its own feature branch, pushed | `[epic.x] base = "feature/x"`, `land = "push"`; specs say `Epic: x` |
| Each worker in its own worktree and branch | `[git] isolation = "worktree"` |

A bead whose base is not the checked-out branch, or that lands as a pull
request, gets its own worktree under `.worktrees/` automatically.
`harness/bh config NAME` prints what a bead resolves to.

## The self-filing loop

With `[loop] continuous = true` the run does not end when the first plan
does. Each time the queue runs dry, the orchestrator runs `bh scout`, which
prints `GOAL.md`, the measures against their targets, and what landed beads
left behind, and files the next beads with `bh file`. It stops when the
goal's "Done when" holds, when the budget (`max_filed`) is spent, or when
only your answers are missing.

```toml
[loop]
continuous = true
max_filed = 30

[measure.conformance]
cmd = "make -s conformance-rate"   # last output line ends in a number
better = "up"
target = 97
ratchet = true                     # bh land refuses a bead that lowers it
```

## Commands

`harness/bh --help` lists them all.

| Command | What |
| --- | --- |
| `bh status` | To land, ready, in progress, waiting for you. |
| `bh start NAME` | Prepare the bead's workdir, print its worker prompt. |
| `bh land NAME` | Verify, then commit, merge, push or open a pull request. Safe to run again. |
| `bh block NAME --note Q` | Park a bead on a question; the rest keeps going. |
| `bh seed` | Create beads from the specs; adds new specs and dependencies. |
| `bh file NAME ...` | Write a spec and seed it (follow-ups, self-filed work). |
| `bh scout` | What to file next. |
| `bh measure [--record]` | Run the measures. |
| `bh ship [--epic E]` | Push the base branch and open its pull request; with `land = "pr"`, list the beads' pull requests. |
| `bh config [NAME]`, `bh doctor`, `bh journal` | Settings, checks, the run's log. |

Requirements: [beads](https://github.com/gastownhall/beads) (`bd`), git,
Python 3.9 or later, `gh` for pull requests, and an agent that can run
subagents in parallel (Claude Code).

## Contents

| Path | What |
| --- | --- |
| `harness/` | Goes into a project (`./install.sh project DIR`): `bh`, `config.toml`, `CONTRACTS.md`, `GOAL.md`, `worker.md`, spec templates. |
| `skills/beads-harness` | Start here: install on a machine, which skill to use when, the commands. |
| `skills/beads-harness-bootstrap` | Set up a project. |
| `skills/beads-harness-plan` | Decisions, landing, contracts, specs with proof, seeding. |
| `skills/beads-harness-run` | The orchestrator loop, resuming, shipping. |
| `skills/beads-harness-worker` | The protocol for one worker. |
| `skills/beads-harness-verify` | Check and land a closed bead. |
| `skills/beads-harness-follow-ups` | Turn gaps into beads or quick fixes. |
| `skills/beads-harness-loop` | Continuous mode: goal, measures, self-filed beads. |

## Lessons built in

- Seams as code: wave 1 writes compiling interfaces, so contracts cannot
  drift the way prose does.
- A walking skeleton in wave 1, so integration gaps show up early.
- Disjoint ownership, checked by `bh doctor` and `bh land`, and one commit per bead.
- Shared manifests and schemas belong to the orchestrator; dependencies are
  resolved before the wave that needs them.
- Product decisions that cross beads are settled before wave 1.
- Every bead's proof is re-run by `bh land`, not trusted, and a bead counts
  for its dependents only after it lands.
- Landing is one command that stops at the first failure; nobody chains
  commit, merge and push by hand.
- A journal carries decisions between sessions, so a stopped run resumes.
- Work that beads leave behind, and measures short of their target, become
  the next beads.

## License

[MIT](LICENSE)
