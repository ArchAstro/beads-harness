# Contracts for parallel work

Read this before you start a bead. It defines the seams between beads, so
workers can build at the same time. If a seam here is wrong, do not work
around it: write `bd note <id> "..."` and tell the orchestrator in your report.

## What we build

<One paragraph: the product, and what is real versus stubbed or faked locally.>

| Production | Local stand-in |
| --- | --- |
| <service> | <fake or emulator, where it lives> |

## Layout and ownership

Each bead owns the paths in its `Owns:` line. Edit only those. Read anything.

```
<dependency manifests, lockfiles>    orchestrator only (ask in a bead note)
<schemas / protos>                   orchestrator only
<generated code>                     generated, never edit
<path>/<pkg>/                        the bead that names it
```

## Conventions

- Run `source harness/env.sh` first in every shell.
- <Language skills to load, test command, lint command.>
- Tests prove behavior that matters (conflicts, limits, authorization), not
  every getter. Hand-written fakes, no mocking libraries.
- Do not push, add dependencies, or run commands that rewrite shared
  manifests. Ask in a bead note. Your worker prompt says whether you commit.
- Never write outside the repository (nothing under the home directory).
  Stop only processes you started, by PID.
- Never put secrets, tokens, or personal data in code, tests, logs, or beads.

## Package APIs (the seams)

The interface bead writes these as compiling code. This section points at it:
<path to interfaces>. A bead may add to a package it owns, but must keep the
names and meanings there.

## Shared protocols

<Wire formats, event kinds, error codes that more than one bead touches.>

## Local machine rules

<Anything that bit a worker on this machine: allowed binary paths, browser
policy, ports in use. Add to this section whenever a worker reports one.>
