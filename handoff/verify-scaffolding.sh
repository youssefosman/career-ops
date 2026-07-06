#!/usr/bin/env bash
# Verify the Fable-handoff scaffolding is intact — run after every
# `update-system.mjs apply` (updates rewrite CLAUDE.md and can drop the
# local-additions section) and whenever something judgment-related seems missing.
# Exit 0 = intact; exit 1 = lists what is missing.
set -u
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
fail=0
miss() { echo "MISSING: $1"; fail=1; }

grep -q "## Local additions" "$REPO_ROOT/CLAUDE.md" \
  || miss "CLAUDE.md '## Local additions' section (restore per modes/update.md Step 4, or from git history: git log --oneline -- CLAUDE.md)"

for f in \
  .claude/agents/deep-reasoner.md \
  .claude/agents/fast-worker.md \
  .claude/agents/skeptic.md \
  .claude/skills/career-ops-fork-maintenance/SKILL.md \
  .claude/skills/career-ops-remote-session/SKILL.md \
  handoff/install.sh \
  handoff/user-layer/CLAUDE.md \
  handoff/user-layer/skills/fable-judgment/SKILL.md \
  handoff/user-layer/skills/plan-then-execute/SKILL.md \
  handoff/user-layer/skills/verify-before-done/SKILL.md \
  handoff/user-layer/skills/debug-method/SKILL.md \
  handoff/user-layer/skills/review-standards/SKILL.md \
  handoff/user-layer/skills/claude-md-gardening/SKILL.md \
  handoff/user-layer/skills/handoff/SKILL.md \
  handoff/user-layer/skills/distill/SKILL.md \
; do
  [ -f "$REPO_ROOT/$f" ] || miss "$f (restore: git checkout \$(git log -1 --format=%H -- $f) -- $f)"
done

if [ "$fail" -eq 0 ]; then
  echo "scaffolding intact ($(date -u +%Y-%m-%d))"
else
  echo "scaffolding DAMAGED — restore the files above before continuing."
fi
exit "$fail"
