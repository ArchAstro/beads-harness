---
name: beads-harness-plan
description: Use after beads-harness-bootstrap, when you turn a design or a goal into a bead graph for parallel workers ("bead this out", "split this into beads", "plan the waves", "write the bead specs"). Settles the product decisions, writes CONTRACTS.md, the interface and walking-skeleton beads, one spec per unit of work with ownership and proof, resolves shared dependencies, and seeds the graph.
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

## 2. Write `harness/CONTRACTS.md`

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

## 3. Write the specs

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
   - `Deps:` only real dependencies. Fewer dependencies mean wider waves.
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

## 4. Resolve shared dependencies first

Add every dependency the specs name to the manifests now, install
frontend packages, generate schema code, and check the repo builds. A worker
blocked on a missing lockfile entry waits for you.

## 5. Preflight the risky libraries

For each library or service the design depends on, write a tiny test that
proves it works in this environment (for example: the storage library
against the local fake). A wrong assumption here fails every worker at once.

## 6. Seed

`harness/seed`, then `harness/status`. Wave 1 should be several beads wide.
Commit the specs, `CONTRACTS.md`, and `harness/ids.json`.

Next: `beads-harness-run`.
