---
name: beads-harness-follow-ups
description: Use when a beads harness run leaves gaps, loose ends, or new asks ("bead the gaps out", "fix the loose ends", "do the follow-ups", "what's left?"). Lists what landed beads left behind with `harness/bh scout`, sorts each item into fix now, new bead, or won't fix, files the beads with `harness/bh file`, and runs them.
---

# Turn gaps into beads

1. **Collect.** `harness/bh scout` prints the `Left:` paragraphs of landed
   beads not handled yet, the measures, and the questions waiting for the
   person. Add the integration and UX reports and the person's asks.
2. **Sort** each item:
   - **Fix now**, yourself, when it is a few lines in one place, with that
     package's tests.
   - **Bead**, when it needs design or more than one file.
   - **Won't fix**, with the reason, when it is intended or blocked outside
     the project: `harness/bh journal add "won't fix: ... because ..."`, so
     nobody reopens it.
3. **Group by owner.** Gaps in the same package go in one bead, so two beads
   never edit one path at the same time. `harness/bh doctor` reports
   overlapping `Owns:`.
4. **Contracts first.** If a gap needs a schema or protocol change, make it
   yourself before filing, regenerate code, and say in each spec what
   changed.
5. **File.** One command per bead; it writes the spec and seeds it:

   ```sh
   harness/bh file 31-store-retries --title "store: retry on conflict" \
     --owns internal/store/ --deps 04-store --from 04-store \
     --verify "go test -race ./internal/store/..." --body - <<'SPEC'
   What to build, pointing at the code. Prove: the hard case; break it once.
   SPEC
   ```

   `--from` names the bead that left the gap. Add `--person` when the
   person asked for it (it does not count against the self-filing budget).
   To add a dependency to a seeded bead, add it to the spec's `Deps:` and
   run `harness/bh seed`.
6. `harness/bh scout --mark` so the handled leftovers are not listed again.
7. **Run** with `beads-harness-run`. Tell the person the list: fixed now,
   beaded, won't fix.
