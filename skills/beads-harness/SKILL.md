---
name: beads-harness
description: Use when someone wants to build a project with several agent workers in parallel on a beads work graph, or asks how to use or install the beads harness ("use beads-harness", "install the beads harness on this machine", "parallelize this build with beads", "how does the harness work", "what do I run next"). Also use when another beads-harness-* skill or the bd command is missing on this machine. Installs the harness on the machine (clone, bd, skills), then tells you which skill handles each step, from project setup to follow-ups.
---

# Use the beads harness

The harness builds one project with several agent workers at the same time,
in one checkout. Beads (`bd`) holds the work graph. You, the main session,
are the orchestrator: you start one worker per ready bead, re-run each
bead's proof when it closes, commit it, and start the next wave.

Start here. Do section 1 once per machine, then follow section 2.

## 1. Bootstrap the machine (once)

Every command is safe to run again.

1. Check what is already there:

   ```sh
   bd --version; python3 --version; git --version
   ls "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills" | grep beads-harness
   ```

   If `bd` runs and seven `beads-harness*` skills are listed, skip to
   section 2.
2. Clone the harness and install. The clone must stay: the skills are
   symlinks into it.

   ```sh
   export BEADS_HARNESS_HOME="${BEADS_HARNESS_HOME:-$HOME/.beads-harness}"
   [ -d "$BEADS_HARNESS_HOME/.git" ] || git clone https://github.com/ArchAstro/beads-harness "$BEADS_HARNESS_HOME"
   git -C "$BEADS_HARNESS_HOME" pull --ff-only
   "$BEADS_HARNESS_HOME/install.sh"
   ```

   `install.sh` runs `brew install beads` when `bd` is missing and links
   every skill into `~/.claude/skills/`. Without Homebrew, install `bd` from
   <https://github.com/gastownhall/beads> first, then run it again.
3. On a managed machine that only runs binaries from certain paths, set
   `BEADS_HARNESS_HOME` to a path inside one before step 2.
4. Check: `bd --version` prints a version, and step 1 lists seven skills.
   Skills linked during a session may not load until the next one. Until
   then, read them from `$BEADS_HARNESS_HOME/skills/<name>/SKILL.md`.
5. To update later: run step 2 again. To remove: delete the
   `beads-harness*` links in `~/.claude/skills/` and the clone.

## 2. Which skill does what

Work through these in order, in the project you want to build.

| Step | The person says | Skill | Done when |
| --- | --- | --- | --- |
| 1 | "Set up the beads harness here." | `beads-harness-bootstrap` | `harness/status` prints three empty sections |
| 2 | "Bead out <goal or design doc>." | `beads-harness-plan` | `harness/status` shows a first wave several beads wide |
| 3 | "Run the harness." | `beads-harness-run` | no bead is open, the demo passes, its negative control fails |
| 3a | (each closed bead) | `beads-harness-verify` | the proof is re-run and the bead is committed |
| 4 | "Bead out the gaps." | `beads-harness-follow-ups` | every gap is fixed, beaded, or marked won't fix |

Workers load `beads-harness-worker`. You do not, unless you are one.

To find where a project is: no `harness/` directory means step 1; no
`harness/ids.json` means step 2; otherwise run `harness/status` and continue
step 3.

## 3. Commands in a project

Run `source harness/env.sh` first in every shell.

| Command | What |
| --- | --- |
| `harness/seed` | Create beads from `harness/beads/*.md`. Adds only new specs. |
| `harness/status` | Ready, in-progress, and blocked beads. |
| `harness/check-ownership NAME` | Files changed outside the bead's `Owns:` paths (exit 1 if any). |
| `harness/commit-bead NAME` | Commit only the bead's paths, with its close reason as the message. |
| `bd show ID` | A bead's spec, notes, and close reason. |
| `bd note ID "..."` | Leave a note on a bead (a blocker, a seam change). |

## 4. Rules that make it work

1. Settle the decisions that cross beads before wave 1.
2. Wave 1 is compiling interfaces and a walking skeleton.
3. Every bead owns paths no other running bead owns. Shared manifests,
   lockfiles, and schemas belong to the orchestrator.
4. Every spec says how to prove the bead, including breaking the code once
   to show a test fails.
5. A worker's report is a claim. Re-run the proof before anything depends
   on it.
6. One commit per bead, made by the orchestrator.
