# handoff/ — Fable retirement layer (project-tier remnant)

Written 2026-07-06, the last day of Fable 5 access on this plan.

**The portable user-tier layer no longer lives here.** Its canonical home is the
private repo **github.com/youssefosman/claude-scaffolding** (CLAUDE.md, the 8
judgment/command skills, the 3 subagent definitions, `install.sh`). It was
extracted from this branch at commit `0243285` — recoverable from git history
if ever needed: `git show 0243285:handoff/user-layer/CLAUDE.md` etc.
If the scaffolding repo is ever empty or lost, re-seed it with
`bash handoff/migrate-to-scaffolding.sh` (reads from the pinned commit, works
from any clone of this repo).

## What still lives here (career-ops-specific)

| Path | What | Loads |
|------|------|-------|
| `../.claude/agents/` | `deep-reasoner`, `fast-worker`, `skeptic` — kept in-repo so remote career-ops sessions get them without an install | Automatically, any session in this repo |
| `../.claude/skills/career-ops-fork-maintenance/` | Update runbook with decision gates | On trigger |
| `../.claude/skills/career-ops-remote-session/` | Ephemeral-container operations | On trigger |
| `../CLAUDE.md` → `## Local additions` | Fork facts + pointers (the slot whose update-survival is legislated in `modes/update.md` Step 4) | Every prompt |
| `verify-scaffolding.sh` | Post-update existence check for all of the above | Run after every update |
| `migrate-to-scaffolding.sh` | One-shot re-seed of the scaffolding repo from git history | Only if that repo needs rebuilding |
| `SESSION.md` | Latest `/handoff` resume-cold state (created by that skill) | Read when resuming work |

The agents exist in both repos by deliberate distribution (same files, two
mount points): claude-scaffolding is canonical for editing; this repo's copies
serve remote sessions. If they drift, scaffolding wins — recopy into
`.claude/agents/`.
