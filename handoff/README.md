# handoff/ — the Fable retirement layer

Written 2026-07-06, the last day of Fable 5 access on this plan. This directory is the durable form of that model's judgment: standards, procedures, and project knowledge that future sessions (Opus 4.8 / Sonnet 5, any machine) inherit as files rather than as live reasoning.

**Why it lives in the repo:** remote Claude Code sessions run in ephemeral containers where `~/.claude` is recreated from nothing each time. Anything not committed here does not survive. This path (`handoff/`) is also outside `update-system.mjs`'s SYSTEM_PATHS manifest, so career-ops updates can never overwrite it (verified against the v1.17.0 manifest).

## Layout

| Path | What | Loads |
|------|------|-------|
| `user-layer/CLAUDE.md` | User-tier working rules + model routing | After install: every prompt, every project |
| `user-layer/skills/` | 6 portable judgment skills + `/handoff` + `/distill` | After install: on trigger, every project |
| `../.claude/agents/` | `deep-reasoner` (opus), `fast-worker` (sonnet), `skeptic` (opus, read-only) | In-repo sessions automatically; other projects after install |
| `install.sh` | Copies all of the above into `~/.claude` | Run once per machine |
| `verify-scaffolding.sh` | Checks the whole layer is intact | After every career-ops update |
| `SESSION.md` | Latest `/handoff` resume-cold state (created by the skill) | Read at session start when resuming work |

## Install on a new machine

```bash
bash handoff/install.sh
```

Never clobbers: an existing differing file gets a `.new` sibling and a printed diff for deliberate merging. Re-run any time; it is idempotent.

## Project-tier judgment

Lives where this repo's harness auto-loads it, not here: the "Local additions" section at the bottom of `CLAUDE.md` (the slot after `@AGENTS.md`, whose survival across updates is legislated in `modes/update.md` Step 4), plus the two project skills in `.claude/skills/career-ops-fork-maintenance/` and `.claude/skills/career-ops-remote-session/`.
