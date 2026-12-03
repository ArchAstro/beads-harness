---
name: beads-harness-bootstrap
description: Use when you set up the beads harness for parallel agent work in a project, or on a new machine ("set up the harness", "bootstrap beads", "install beads-harness", "I want to parallelize this with beads"). Installs bd and the harness skills, copies the harness into the project, runs bd init and removes its side effects, and checks that everything runs. Run it once per machine and once per project, before beads-harness-plan.
---

# Bootstrap the beads harness

The harness lives in `ArchAstro/beads-harness`. This skill installs it on the
machine and sets it up in one project. Every step is safe to run again.

## 1. Machine (once)

1. Install the harness on the machine with the `beads-harness` skill
   (section 1), or directly:

   ```sh
   export BEADS_HARNESS_HOME="${BEADS_HARNESS_HOME:-$HOME/.beads-harness}"
   [ -d "$BEADS_HARNESS_HOME/.git" ] || git clone https://github.com/ArchAstro/beads-harness "$BEADS_HARNESS_HOME"
   git -C "$BEADS_HARNESS_HOME" pull --ff-only
   "$BEADS_HARNESS_HOME/install.sh"
   ```

   On a managed machine that only runs binaries from certain paths, set
   `BEADS_HARNESS_HOME` to a path inside one first.
2. `install.sh` runs `brew install beads` when `bd` is missing and symlinks
   every `skills/*` into `~/.claude/skills/`. Check: `bd --version`.
3. Python 3 must be on PATH (the harness scripts use it). Bash 3.2 is fine.

## 2. Project (once per project)

Run from the project root.

1. Copy the harness, skipping files that exist. The clone is where the
   skill links point (`~/.beads-harness` unless you chose another path):

   ```sh
   home=$(cd "$(dirname "$(readlink "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills/beads-harness-bootstrap")")/.." && pwd)
   cp -Rn "$home/harness" ./harness
   ```

   Edit `harness/env.sh` for the project's
   toolchains: put the right `go`, `node`, or `python` first on PATH, unset
   anything that breaks plain tool runs (for example `GOFLAGS`), and set
   `GIT_TERMINAL_PROMPT=0` and `GOPRIVATE` for private modules.
2. Make sure the project is a git repo with a first commit
   (`git init -b main` if needed). The harness commits per bead.
3. `BD_NON_INTERACTIVE=1 bd init --prefix <2-3 letters> --non-interactive`.
4. Undo `bd init`'s side effects that the harness does not want:
   - It writes agent instruction files (`AGENTS.md`, a beads block in
     `CLAUDE.md`) and `.codex/`, `.cursor/`, `.agents/`. Keep the
     `CLAUDE.md` block if the team uses bd elsewhere; delete `.codex/`,
     `.cursor/` and `.agents/` unless those tools are in use.
   - It adds a `SessionStart` hook (`bd prime`) to `.claude/settings.json`.
     Remove it: workers get their context from `worker.md`, and a hook that
     runs in every session is noise for the person.
   - It adds ignore rules for its Dolt files. Keep them. Add `harness/ids.json`
     to git (the bead ids), not to `.gitignore`.
5. Add the project's build and test commands to `CLAUDE.md` (a short
   section), and tell agents to `source harness/env.sh` first.
6. Check it runs: `harness/status` prints three empty sections;
   `harness/seed` with no specs prints nothing and exits 0.
7. Commit: `git add -A && git commit -m "Add the beads harness"`.

## 3. Things that cost time before

- A manifest command that resolves every dependency's test dependencies
  (for example `go mod tidy`) can hang for an hour on a private repo it
  cannot reach. Set `GIT_TERMINAL_PROMPT=0` and `GOPRIVATE` in `env.sh`, add
  dependencies by name (`go get pkg@version`), and tell workers never to run
  the tidy command.
- pnpm 10 and later block package install scripts. Approve the ones a tool
  needs (`pnpm approve-builds esbuild`) during bootstrap, not mid-wave.
- On a managed laptop, a visible Chrome cannot be driven over DevTools
  ("Remote Debugging Not Permitted"), and browser tools can attach to the
  person's own Chrome. Workers use their own headless Chrome with its own
  profile and port, and never the person's browser. Write this into the
  project's `CONTRACTS.md` "Local machine rules".
- Hooks that block shell patterns (for example recursive `grep`) stop
  workers. List the project's hooks at bootstrap and tell workers what to
  use instead (`rg`).

Next: `beads-harness-plan`.
