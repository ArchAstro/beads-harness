---
name: beads-harness
description: Use when someone wants to build a project with several agent workers in parallel on a beads work graph, or asks how to use, configure or install the beads harness ("use beads-harness", "install the beads harness on this machine", "parallelize this build with beads", "how does the harness work", "what do I run next", "make the beads open pull requests", "have this epic work against a feature branch and push", "which branch do the beads land on", "make the harness keep going on its own", "how do I use harness/bh"). Also use when another beads-harness-* skill or the bd command is missing on this machine. Installs the harness on the machine, teaches the `harness/bh` command and `harness/config.toml` (base branch, commit, push or pull request, epics, worktrees, gates, the self-filing loop) with a worked run, and says which skill handles each step.
---

# Use the beads harness

The harness builds one project with several agent workers at the same time,
in one checkout or a worktree each. Beads (`bd`) holds the work graph. You,
the main session, are the orchestrator: you start one worker per ready bead,
land each bead when it closes (its proof re-run, then a commit, a push, or a
pull request, as `harness/config.toml` says), and start what that made
ready. In continuous mode you also file the next beads yourself.

Start here. Do section 1 once per machine, then follow section 2.

## 1. Bootstrap the machine (once)

Every command is safe to run again.

1. Check what is already there:

   ```sh
   bd --version; python3 --version; git --version
   ls "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills" | grep beads-harness
   ```

   If `bd` runs and eight `beads-harness*` skills are listed, skip to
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
4. Check: `bd --version` prints a version, and step 1 lists eight skills.
   Skills linked during a session may not load until the next one. Until
   then, read them from `$BEADS_HARNESS_HOME/skills/<name>/SKILL.md`.
5. To update later: run step 2 again. To remove: delete the
   `beads-harness*` links in `~/.claude/skills/` and the clone.

## 2. Which skill does what

Work through these in order, in the project you want to build.

| Step | The person says | Skill | Done when |
| --- | --- | --- | --- |
| 1 | "Set up the beads harness here." | `beads-harness-bootstrap` | `harness/bh doctor` reports 0 problems |
| 2 | "Bead out <goal or design doc>." | `beads-harness-plan` | `harness/bh status` shows a first wave several beads wide |
| 3 | "Run the harness." | `beads-harness-run` | every bead landed, the demo passes, it is shipped |
| 3a | (each closed bead) | `beads-harness-verify` | `harness/bh land NAME` succeeded |
| 4 | "Bead out the gaps." | `beads-harness-follow-ups` | every gap is fixed, beaded, or marked won't fix |
| 5 | "Keep going on your own." | `beads-harness-loop` | the goal is met or the budget is spent |

Workers load `beads-harness-worker`. You do not, unless you are one.

To find where a project is: no `harness/` directory means step 1; no
`harness/ids.json` means step 2; otherwise run `harness/bh status` and
continue step 3. A `harness/` with no `bh` in it is an older harness:
update it with `install.sh project .` from the clone (bootstrap, section 2).

## 3. One run, start to finish

Every step is a `harness/bh` command. Run them from the project root.
`NAME` is a spec's file name without `.md` (`04-store`), never a bead id.

```sh
harness/bh doctor                 # setup and specs are sound (fix every PROBLEM)
harness/bh seed                   # specs in harness/beads/ become beads
harness/bh status                 # one progress line, then what to do next
harness/bh config 04-store        # where this bead works and how it lands

harness/bh start 04-store         # prints the worker prompt -> give it to a new
harness/bh start 05-api           #   background worker, one per ready bead,
                                  #   all in the same message

# a worker reports back (it closed its bead with a report ending "Left: ...")
harness/bh land 04-store          # ownership -> Verify: -> gates -> commit/merge/push/PR
harness/bh status                 # start what that made ready; repeat

harness/bh scout                  # queue empty: what beads left behind, measures
harness/bh ship                   # push the base branch, open its pull request
```

What you do when a command refuses:

| It says | Do |
| --- | --- |
| `waits for: X` | X is closed but not landed, or still open. Land X first. |
| `waits for: X (pull request open, waits for its merge: URL)` | `after = "merge"`: get URL reviewed and merged, then `bh status`. |
| `is in_progress` on `land` | The worker has not closed it. Wait for its report, or `land NAME --close "<report>"` if you finished it yourself. |
| `outside NAME's paths: F` | Accept the file with `land NAME --also F`, or move the change to the bead that owns it. |
| `verify failed` / `gate failed` | Send the output to the worker. Never weaken the command. |
| `conflicts in:` | In the worktree it names: merge the base, resolve, re-run the proof, land again. |
| `makes a ratcheted measure worse` | Fix it, or `land NAME --accept "<reason>"` when the loss is intended. |
| `works against B but this checkout is on A` | Set `isolation = "auto"` or `"worktree"`, or switch the checkout to B. |
| `the budget ... is spent` on `file` | Stop and report. The person raises `[loop] max_filed`, or use `--person` for their own asks. |

`land` is safe to run again after any failure. Never commit, merge, or push
a bead by hand.

## 4. Configure it: `harness/config.toml`

When the person says how work should flow, edit `harness/config.toml`, then
confirm with `harness/bh config NAME` and tell them the line it prints. Do
this before starting workers; do not decide it bead by bead in prose.

| The person says | Write |
| --- | --- |
| nothing about git | Leave the defaults: one commit per bead on the checked-out branch, nothing pushed. Ask once, before wave 1, how they want it shipped. |
| "push as you go" / "just push to main" | `[git]` `land = "push"` |
| "do it on a feature branch" | `[git]` `base = "feature/x"` (created on first use), `land = "push"` |
| "one PR at the end, a commit per bead" | `[git]` `base = "feature/x"`, `land = "push"`, `pr = true`, `into = "main"`; at the end `harness/bh ship` |
| "each bead needs its own PR" | `[git]` `land = "pr"` (PRs go against `base`) |
| "each bead a PR, and don't start the next until it merges" | `[git]` `land = "pr"`, `after = "merge"` |
| "only this bead needs a PR" | In that spec, under `Deps:`: `Land: pr` |
| "this bead goes against release-2" | In that spec: `Base: release-2` |
| "this epic works on feature/y and just pushes" | `[epic.y]` `base = "feature/y"`, `from = "main"`, `land = "push"`; each of its specs gets `Epic: y` |
| "...and a PR for the epic when it's done" | add `pr = true`, `into = "main"` to `[epic.y]`; then `harness/bh ship --epic y` |
| "workers keep stepping on each other" | `[git]` `isolation = "worktree"` |
| "run the full test suite before anything lands" | `[gates]` `check = ["make test"]` |
| "add our commit trailer" | `[git]` `trailer = "Co-Authored-By: ..."` |
| "keep going until X" / "don't stop" | `[loop]` `continuous = true`, then `beads-harness-loop` |
| "never let the pass rate drop" | `[measure.<name>]` with `ratchet = true` (`beads-harness-loop`) |

Settings resolve in this order, later wins: `[git]`, then the spec's
`[epic.<Epic>]`, then the spec's own headers.

A complete example: the run goes to a feature branch with one pull request,
one epic has its own pushed branch, and the suite gates every landing.

```toml
[git]
base = "feature/billing"
land = "push"
pr = true
into = "main"
trailer = "Co-Authored-By: Claude <noreply@anthropic.com>"

[gates]
check = ["make lint", "make test"]

[epic.invoices]
base = "feature/invoices"
from = "feature/billing"
land = "push"
pr = true
into = "feature/billing"
```

All keys:

| Key | Values | Meaning |
| --- | --- | --- |
| `[git] base` | branch, `""` | Branch beads work against. `""` is the branch checked out now. |
| `[git] land` | `commit`, `push`, `pr` | Commit on base; commit and push base; or push the bead's branch and open a pull request against base. |
| `[git] isolation` | `auto`, `shared`, `worktree` | `shared`: all workers in this checkout. `worktree`: a worktree and branch per bead under `.worktrees/`. `auto`: shared unless the bead lands as a pull request or its base is not checked out here. |
| `[git] after` | `land`, `merge` | When a bead counts as done for its dependents: once landed, or (for a pull request) once merged. Also an `After:` spec header. |
| `[git] pr`, `into`, `draft` | bool, branch, bool | `bh ship` opens one pull request from base into `into` (default: the remote's default branch). Not a draft unless `draft = true`. |
| `[git] remote`, `branch`, `trailer` | | Remote name; bead branch name (`bead/{name}`); last line of each commit. |
| `[epic.<name>]` | `base`, `from`, `land`, `pr`, `into`, `isolation` | The same keys for specs with `Epic: <name>`. `from`: what a new base branch is cut from. |
| `[gates] check` | list of commands | Must pass on the base branch, with the bead merged, before it lands. |
| `[loop]` | `continuous`, `max_filed`, `max_open`, `goal` | The self-filing loop and its budget. |
| `[measure.<name>]` | `cmd`, `better`, `target`, `ratchet` | A number the run tracks; with `ratchet`, landings may not make it worse. |
| `label`, `beads_dir`, `project` | | bd label of this harness; a private beads database for a worktree checkout; name in prompts. |

Spec headers (the lines under the `# title`, before the first blank line):

| Header | Meaning |
| --- | --- |
| `Owns:` | Paths the bead may change, in backticks. A trailing `/` owns the directory. |
| `Deps:` | Spec names it waits for, or `none`. |
| `Verify:` | A command `bh land` re-runs. One per line; repeat the header for more. |
| `Epic:`, `Base:`, `Land:`, `Isolation:`, `After:`, `Priority:` | Per-bead overrides. |

Things to know:

1. Two beads that depend on each other must land on the same base (or the
   dependency lands as a pull request, and the dependent is stacked on its
   branch). `harness/bh doctor` reports the mismatch.
2. With `land = "pr"`, a bead has landed when its pull request is open, not
   when it is merged. Dependents start on top of its branch, unless
   `after = "merge"`: then they wait until the pull request merges, and
   `bh status` shows each one waiting with the pull request it waits for.
3. In a worktree, the worker commits on its own branch; in a shared
   checkout it never commits. `harness/bh start` writes the right rule into
   the worker prompt, so always start workers from its output.
4. `harness/bh` keeps a journal (`harness/journal.md`). Read
   `harness/bh journal 30` at the start of every session.

## 5. All commands

Run `source harness/env.sh` first in every shell.

| Command | What |
| --- | --- |
| `harness/bh status` | What to land, what is ready, in progress, waiting for the person. |
| `harness/bh start NAME` | Prepare the bead's workdir and print its worker prompt. A new worktree starts from the base fast-forwarded to the remote, plus the branch of each dependency whose pull request is still open. |
| `harness/bh land NAME` | Ownership, `Verify:` commands, gates; then commit, merge, push or pull request. |
| `harness/bh block NAME --note Q` | Park a bead on a question for the person (`unblock` to resume). |
| `harness/bh seed` | Create beads from `harness/beads/*.md`. Adds new specs and new dependencies. |
| `harness/bh file NAME ...` | Write a new spec and seed it. |
| `harness/bh scout` | What to file next: goal, measures, what beads left behind, budget. |
| `harness/bh ship` | Push the base branch and open its pull request. When every bead went out as its own pull request (`land = "pr"`), it lists them with their state instead and pushes nothing. |
| `harness/bh config [NAME]` | Settings in effect; for one bead: its branch, landing, workdir. |
| `harness/bh doctor` | Check the setup and the specs. Also notes when the project's `harness/bh` is behind the installed one (`~/.beads-harness/install.sh project .` updates it). |
| `harness/bh journal [N]` | The run's log. |
| `bd show "$(harness/bh id NAME)"` | A bead's spec, notes, and close reason. |
| `bd note ID "..."` | Leave a note on a bead (a blocker, a seam change). |

## 6. Rules that make it work

1. Settle the decisions that cross beads before wave 1.
2. Wave 1 is compiling interfaces and a walking skeleton.
3. Every bead owns paths no other running bead owns. Shared manifests,
   lockfiles, and schemas belong to the orchestrator.
4. Every spec says how to prove the bead, including breaking the code once
   to show a test fails.
5. A worker's report is a claim. Re-run the proof before anything depends
   on it.
6. One commit per bead, made by `harness/bh land`. A bead counts for its
   dependents only after it has landed.
7. Where the work goes (branch, push, pull request) is written in
   `harness/config.toml`, not decided bead by bead.
