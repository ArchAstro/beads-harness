# Goal

<One paragraph: what this run is for. The orchestrator reads it every time the
queue runs dry, to decide what to file next.>

## Done when

<The condition that ends the run, as something a command can check: a measure
in config.toml at its target, a demo that passes, a list with every box ticked.
Without one, the loop stops when its budget ([loop] max_filed) is spent.>

## Where the next beads come from, in order

1. `Left:` paragraphs of landed beads (`harness/bh scout` lists them).
2. Measures below their target: the largest gap first, by cause.
3. Gaps between the goal above and what exists.
4. Hardening: the hard cases no test covers yet.

## May not be filed without the person

- A product decision, or a change to a decision in CONTRACTS.md.
- A new dependency, service, or cost.
- Work outside <the paths or areas in scope>.

Park these with `harness/bh block NAME --note "..."` or list them in the report.
