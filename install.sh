#!/bin/sh
# Installs bd (beads) and links the harness skills into ~/.claude/skills.
#   ./install.sh                 this machine (from a clone), or:
#   curl -fsSL https://raw.githubusercontent.com/ArchAstro/beads-harness/main/install.sh | sh
#   ./install.sh project [DIR]   put the harness in a project, or update the one
#                                there: bh and the templates are replaced, your
#                                config, contracts, goal, env, worker prompt and
#                                specs are kept
# On its own it clones the repo into $BEADS_HARNESS_HOME (default
# ~/.beads-harness) first. Safe to run again; it also updates that clone.
set -eu
repo=https://github.com/ArchAstro/beads-harness
here=$(cd "$(dirname "$0")" 2>/dev/null && pwd || pwd)
if [ ! -f "$here/skills/beads-harness/SKILL.md" ]; then
  here=${BEADS_HARNESS_HOME:-$HOME/.beads-harness}
  if [ -d "$here/.git" ]; then
    git -C "$here" pull --ff-only
  else
    git clone "$repo" "$here"
  fi
fi
if [ "${1:-}" = project ]; then
  dest=${2:-.}/harness
  mkdir -p "$dest/beads"
  for f in bh seed status check-ownership commit-bead README.md; do
    cp "$here/harness/$f" "$dest/$f"
  done
  cp "$here"/harness/beads/_*.md "$dest/beads/"
  for f in config.toml CONTRACTS.md GOAL.md env.sh worker.md; do
    if [ -e "$dest/$f" ]; then echo "kept $dest/$f"; else cp "$here/harness/$f" "$dest/$f"; fi
  done
  chmod +x "$dest/bh" "$dest/seed" "$dest/status" "$dest/check-ownership" "$dest/commit-bead"
  if grep -q '{{BEAD_ID}}' "$dest/worker.md" && ! grep -q '{{WORKDIR}}' "$dest/worker.md"; then
    echo "note: $dest/worker.md is from an older harness. Compare it with $here/harness/worker.md:"
    echo "      bh start fills in {{WORKDIR}}, {{GIT_RULES}}, {{OWNS}}, {{VERIFY}} and {{BD}}."
  fi
  echo "harness: $dest (next: $dest/bh doctor)"
  exit 0
fi
if ! command -v bd >/dev/null 2>&1; then
  if command -v brew >/dev/null 2>&1; then
    brew install beads
  else
    echo "Install beads first: https://github.com/gastownhall/beads" >&2
    exit 1
  fi
fi
command -v python3 >/dev/null 2>&1 || echo "warning: python3 is not on PATH; the harness needs it (3.9 or later)" >&2
skills_dir=${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills
mkdir -p "$skills_dir"
for skill in "$here"/skills/*/; do
  name=$(basename "$skill")
  ln -sfn "$here/skills/$name" "$skills_dir/$name"
  echo "linked $name"
done
bd --version
echo "harness: $here"
