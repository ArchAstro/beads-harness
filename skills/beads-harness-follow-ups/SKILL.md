---
name: beads-harness-follow-ups
description: Use when a beads harness run leaves gaps, loose ends, or new asks ("bead the gaps out", "fix the loose ends", "do the follow-ups", "what's left?"). Collects gaps from close reasons and notes, sorts them into new beads by owner, wires their dependencies, and runs them, or fixes the small ones directly.
---

# Turn gaps into beads

1. **Collect.** Read every close reason and note (`bd list --all`, then
   `bd show <id>`), the integration and UX reports, and the person's asks.
   List each gap with its source.
2. **Sort.** For each gap decide:
   - **Fix now**, yourself, when it is a few lines in one place (a message,
     a missing field, an unused parameter), with that package's tests.
   - **Bead**, when it needs design or more than one file.
   - **Won't fix**, with the reason, when it is intended or blocked by
     something outside the project (a policy, another team's repo). Write it
     in the plan or `CONTRACTS.md` so nobody reopens it.
3. **Group beads by owner.** Gaps in the same package go in one bead, so two
   beads never edit one path at the same time. Spec each one like any other
   (`Owns:`, `Deps:`, what to build, **Prove:**).
4. **Contracts first.** If a gap needs a schema or protocol change, make it
   yourself before seeding, regenerate code, and say in each spec what
   changed.
5. **Wire and seed.** Use a dependency where one bead needs another's API;
   leave independent beads parallel. Put integration and the UX pass last.
   `harness/seed` adds only the new specs.
6. **Run** with `beads-harness-run`. Tell the person the list: fixed now,
   beaded (with waves), won't fix.
