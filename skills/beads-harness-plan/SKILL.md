---
name: beads-harness-plan
description: Use after beads-harness-bootstrap, when you turn a design or a goal into a bead graph for parallel workers ("bead this out", "split this into beads", "plan the waves", "write the bead specs"). Settles the product decisions and where the work lands (base branch, push or pull request, epics on feature branches, in harness/config.toml), writes CONTRACTS.md, the interface and walking-skeleton beads, one spec per unit of work with ownership and proof, resolves shared dependencies, and seeds the graph.
---

# Plan the bead graph

The quality of the specs decides the quality of the result. Plan before any
worker starts.

## 1. Settle the decisions that cross beads

List every product and design decision that changes a concept more than one
bead touches (tenancy and visibility, the storage of a shared entity, the
API style, the auth model). Ask the person to settle each before wave 1.
A decision changed after several beads built on it is a refactor across all
of them.

## 2. Settle where the work lands

Ask the person once, then write it in `harness/config.toml`. The
`beads-harness` skill, section 4, maps what they say to the exact lines and
lists every key; check the result with `harness/bh config NAME`:

- the branch beads work against (`[git] base`; a feature branch is created
  on first use);
- what landing does: commit only, push after each bead, or a pull request
  per bead (`land`);
- how the run ships: nothing more, or one pull request from the base branch
  (`pr = true`, `into`);
- whether part of the work is an epic on its own feature branch
  (`[epic.<name>]`, and `Epic: <name>` in those specs);
- whole-build commands that must pass before any bead lands
  (`[gates] check`), and the commit trailer the project uses.

Use `isolation = "worktree"` when workers would fight over one checkout:
a build directory with a lock, generated files, tests that need a clean
tree. Then every bead gets its own worktree and branch.

## 3. Write `harness/CONTRACTS.md`

Fill the template:

- **What we build** and a table of production pieces versus local stand-ins.
- **Layout and ownership**: every path and who owns it. Shared manifests,
  lockfiles and schemas belong to the orchestrator.
- **Conventions**: skills to load, test commands, what workers must not do.
- **Package APIs**: point at the code the interface bead writes. Keep prose
  here short; code holds the contract.
- **Shared protocols**: wire formats, event kinds, error codes, storage
  layout, so two beads agree without talking.
- **Local machine rules**: the hazards from bootstrap.

## 4. Write the specs

One file per bead in `harness/beads/NN-name.md`, from the templates. Number
them so every dependency sorts before the beads that need it.

1. `01-interfaces` (from `_interfaces.md`): every seam as compiling code
   with stubs. The compiler then enforces the contracts; prose seams drift.
2. `02-skeleton` (from `_skeleton.md`): the thinnest end-to-end path through
   every layer. Gaps between layers (a missing endpoint, a runtime file
   nothing serves, a process boundary) show up here, not in the last wave.
3. One bead per component. Each spec has:
   - `Owns:` disjoint from every other bead that can run at the same time.
     Shared files go to the orchestrator.
   - `Deps:` only real dependencies (`none` when there are none). Fewer
     dependencies mean wider waves.
   - `Verify:` the exact command that proves it, one per line. `bh land`
     re-runs these, so they must exit non-zero on failure and run from the
     repo root.
   - What to build, with pointers to the code to port or copy ("port
     `x/y.go`"), the exact names it exports, and its limits and error codes.
   - **Prove:** the exact commands, the hard cases (concurrency, conflicts,
     limits, authorization, failure paths), and "break the code once and
     show a test fails".
4. The last bead is `integration` (from `_integration.md`): wire
   everything, an end-to-end demo through the real client, and a negative
   control that breaks the core guarantee and must make the demo fail.
5. A UX pass bead after integration when there is a UI: drive every flow as
   each role in a headless browser, fix what is off, fresh screenshots.

Size: a bead is one worker's focused session, one package or one UI area.
Split a bead that owns more than two packages or more than one layer.

## 5. Resolve shared dependencies first

Add every dependency the specs name to the manifests now, install
frontend packages, generate schema code, and check the repo builds. A worker
blocked on a missing lockfile entry waits for you.

## 6. Preflight the risky libraries

For each library or service the design depends on, write a tiny test that
proves it works in this environment (for example: the storage library
against the local fake). A wrong assumption here fails every worker at once.

## 7. Seed

`harness/bh doctor` (fix every PROBLEM: overlapping `Owns:`, unknown
dependencies, a bead that waits for one landing on another branch), then
`harness/bh seed` and `harness/bh status`. Wave 1 should be several beads
wide. Spec files can be in any order; dependencies added to a spec later
are picked up by running `seed` again. Commit the specs, `config.toml`,
`CONTRACTS.md`, and `harness/ids.json`.

If the run should keep going past this plan on its own, set up
`beads-harness-loop` now (goal, measures, budget).

Next: `beads-harness-run`.
