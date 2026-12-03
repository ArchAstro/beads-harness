#!/bin/sh
# Installs bd (beads) and links the harness skills into ~/.claude/skills.
# Run it from a clone (./install.sh), or on its own:
#   curl -fsSL https://raw.githubusercontent.com/ArchAstro/beads-harness/main/install.sh | sh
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
if ! command -v bd >/dev/null 2>&1; then
  if command -v brew >/dev/null 2>&1; then
    brew install beads
  else
    echo "Install beads first: https://github.com/gastownhall/beads" >&2
    exit 1
  fi
fi
command -v python3 >/dev/null 2>&1 || echo "warning: python3 is not on PATH; the harness scripts need it" >&2
skills_dir=${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills
mkdir -p "$skills_dir"
for skill in "$here"/skills/*/; do
  name=$(basename "$skill")
  ln -sfn "$here/skills/$name" "$skills_dir/$name"
  echo "linked $name"
done
bd --version
echo "harness: $here"
