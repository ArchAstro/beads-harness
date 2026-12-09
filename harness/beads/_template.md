# <component>: <what it does>
Owns: `<path>/`
Deps: <NN-name>, <NN-name>
Verify: `<the exact test command>`

<What to build, in a few bullets: the API (point at the interface file), the
behavior to port and where it lives today, the limits and error codes.>

Prove: the Verify command, covering <the hard cases: concurrency, conflicts,
limits, authorization, the failure path>. Break the code once and show a test
fails.

<Optional headers, under Deps: `Epic: <name>` (uses [epic.<name>] in
config.toml), `Base: <branch>`, `Land: commit|push|pr`, `Priority: 0-4`.
Delete this paragraph.>
