#!/usr/bin/env bash
# One-shot: seed the private claude-scaffolding repo with the user-tier layer.
#
# Run LOCALLY (needs push rights to the private repo) from inside any clone
# of career-ops. The layer is read from pinned git history — it works even
# after the working tree no longer contains handoff/user-layer/.
#
# Usage: bash handoff/migrate-to-scaffolding.sh [target-repo-url]
#        FORCE=1 bash handoff/migrate-to-scaffolding.sh   (overwrite a seeded repo)
set -euo pipefail

# Last career-ops commit that contains handoff/user-layer/ + .claude/agents/.
SRC_REF="024328512b7a0ed85bc0d91b2688aea9de1df7de"
TARGET_URL="${1:-https://github.com/youssefosman/claude-scaffolding.git}"

git cat-file -e "$SRC_REF" 2>/dev/null \
  || git fetch origin claude/fable-retirement-judgment-5zk4aa \
  || { echo "Cannot find source commit $SRC_REF — run from a career-ops clone."; exit 1; }

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "Cloning $TARGET_URL ..."
git clone --quiet "$TARGET_URL" "$TMP/repo"
if [ -e "$TMP/repo/CLAUDE.md" ] && [ "${FORCE:-0}" != "1" ]; then
  echo "Target already contains CLAUDE.md — looks seeded. Re-run with FORCE=1 to overwrite."
  exit 3
fi

mkdir -p "$TMP/x"
git archive "$SRC_REF" handoff/user-layer .claude/agents | tar -x -C "$TMP/x"

cp    "$TMP/x/handoff/user-layer/CLAUDE.md" "$TMP/repo/CLAUDE.md"
rm -rf "$TMP/repo/skills" "$TMP/repo/agents"
cp -r "$TMP/x/handoff/user-layer/skills"    "$TMP/repo/skills"
mkdir -p "$TMP/repo/agents"
cp    "$TMP/x/.claude/agents/"*.md          "$TMP/repo/agents/"

cat > "$TMP/repo/install.sh" <<'INSTALL'
#!/usr/bin/env bash
# Install the user tier (CLAUDE.md, skills, agents) into ~/.claude.
# Never overwrites a differing file — writes a .new sibling + diff instead.
# Idempotent: re-running after no changes does nothing.
# Usage: bash install.sh   |   CLAUDE_DIR=/custom/path bash install.sh
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="${CLAUDE_DIR:-$HOME/.claude}"
installed=0 skipped=0 conflicted=0
install_file() {
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ ! -e "$dst" ]; then
    cp "$src" "$dst"; echo "  installed: $dst"; installed=$((installed + 1))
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
install_file "$HERE/CLAUDE.md" "$CLAUDE_DIR/CLAUDE.md"
for skill_dir in "$HERE"/skills/*/; do
  install_file "$skill_dir/SKILL.md" "$CLAUDE_DIR/skills/$(basename "$skill_dir")/SKILL.md"
done
for agent in "$HERE"/agents/*.md; do
  install_file "$agent" "$CLAUDE_DIR/agents/$(basename "$agent")"
done
echo
echo "Done: $installed installed, $skipped already current, $conflicted conflicts (.new files written)."
if [ "$conflicted" -gt 0 ]; then
  echo "Merge each .new into the existing file, delete the .new, re-run."
  exit 2
fi
INSTALL
chmod +x "$TMP/repo/install.sh"

cat > "$TMP/repo/README.md" <<'README'
# claude-scaffolding

Personal user-tier layer for Claude Code — working rules, judgment skills, and
subagents that apply to every project on a machine. Written 2026-07-06 during
the Fable 5 retirement handoff; gardened, not archived, ever since.

## Install on a machine

```bash
bash install.sh
```

Copies into `~/.claude`: `CLAUDE.md` (working rules + model routing),
`skills/` (fable-judgment, plan-then-execute, verify-before-done, debug-method,
review-standards, claude-md-gardening, /handoff, /distill), `agents/`
(deep-reasoner, fast-worker, skeptic). Never overwrites a differing file —
conflicts get a `.new` sibling and a printed diff; exit 2 until merged.

## Maintenance

Rule changes flow through the `claude-md-gardening` skill and end-of-session
`/distill` proposals: edit here, commit, re-run `install.sh` on each machine.
Edit `~/.claude` directly only for experiments — this repo is canonical.

## Provenance

Extracted from youssefosman/career-ops, branch
`claude/fable-retirement-judgment-5zk4aa`, commit `0243285` (the layer was
authored and three-pass reviewed there; see that branch's history for the
review trail).
README

cd "$TMP/repo"
git add -A
git commit --quiet -m "Seed user-tier layer from career-ops handoff (commit ${SRC_REF:0:7})"
git push --quiet origin HEAD
echo "Seeded and pushed. Next: bash install.sh (from a clone of the scaffolding repo)."
