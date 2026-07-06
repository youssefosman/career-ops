#!/usr/bin/env bash
# Install the user-tier layer (CLAUDE.md, judgment skills, subagents) into ~/.claude.
# Safe by design: never overwrites an existing file that differs — writes a .new
# sibling and shows the diff instead, so you merge deliberately.
# Idempotent: re-running after no changes does nothing.
#
# Usage: bash handoff/install.sh          (from the repo root)
#        CLAUDE_DIR=/custom/path bash handoff/install.sh
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$HERE")"
CLAUDE_DIR="${CLAUDE_DIR:-$HOME/.claude}"

installed=0 skipped=0 conflicted=0

install_file() { # $1 = source, $2 = destination
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ ! -e "$dst" ]; then
    cp "$src" "$dst"
    echo "  installed: $dst"
    installed=$((installed + 1))
  elif cmp -s "$src" "$dst"; then
    skipped=$((skipped + 1))
  else
    cp "$src" "$dst.new"
    echo "  CONFLICT:  $dst differs — wrote $dst.new; diff follows:"
    diff -u "$dst" "$dst.new" || true
    conflicted=$((conflicted + 1))
  fi
}

echo "Installing user tier into $CLAUDE_DIR"

# 1. User-tier CLAUDE.md
install_file "$HERE/user-layer/CLAUDE.md" "$CLAUDE_DIR/CLAUDE.md"

# 2. Portable skills (judgment + command skills)
for skill_dir in "$HERE"/user-layer/skills/*/; do
  name="$(basename "$skill_dir")"
  install_file "$skill_dir/SKILL.md" "$CLAUDE_DIR/skills/$name/SKILL.md"
done

# 3. Subagents (canonical copies live in the repo's .claude/agents/)
for agent in "$REPO_ROOT"/.claude/agents/*.md; do
  install_file "$agent" "$CLAUDE_DIR/agents/$(basename "$agent")"
done

echo
echo "Done: $installed installed, $skipped already current, $conflicted conflicts (.new files written)."
if [ "$conflicted" -gt 0 ]; then
  echo "Resolve each conflict by merging the .new file into the existing one, then delete the .new."
  exit 2
fi
