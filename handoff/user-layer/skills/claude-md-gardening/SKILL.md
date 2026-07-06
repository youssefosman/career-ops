---
name: claude-md-gardening
description: How to maintain CLAUDE.md files and skills over time — use when adding a rule after a repeated mistake, when a rule seems dead or ignored, during a monthly prune, or when deciding WHERE a new rule belongs (user vs project vs folder tier).
---

# claude-md-gardening

Why this exists: every CLAUDE.md line is read on every prompt. Bloat isn't neutral — it buries the rule that matters under forty that don't. These files are gardened, not archived.

## The three moves

- **Same mistake twice → add a rule.** One occurrence is noise; two is a pattern. Write the rule with its one-line reason ("X, because Y") — the reason is what lets a future model apply it to situations the rule didn't anticipate.
- **Behavior already happens untold → delete the line.** If the model reliably does it without the rule, the line is pure cost. Deleting is a first-class gardening act, not a loss.
- **A rule keeps breaking → mark it IMPORTANT, sparingly.** Emphasis is a currency; each use devalues the others. If more than ~3 rules per file are IMPORTANT, none of them are.

## Where a rule belongs (one altitude, ever)

- True on every project → user tier (`~/.claude/CLAUDE.md`).
- True only in this repo → project tier (`./CLAUDE.md`, or this repo's designated local slot).
- True only in one subtree → folder tier (rare; generated output, customer-facing copy).
- Method-shaped (a procedure, a checklist, >10 lines) → a skill, not a CLAUDE.md line. Skills load on trigger; CLAUDE.md loads always. Put a one-line pointer in CLAUDE.md at most.

**Never duplicate a rule across tiers.** Contradictions between copies get resolved arbitrarily at runtime, which is worse than either version.

## Monthly prune checklist

1. Read each file top to bottom. For each line ask: did this rule change behavior in the last month?
2. Delete lines describing behavior that now happens untold.
3. Merge near-duplicate rules into one, at one altitude.
4. Re-verify any command, path, or version the files claim — stale runbooks are worse than none.
5. Check total length: user and project tiers each comfortably under 200 lines; a SKILL.md under 500.

## Worked example

Session log shows the model twice ran `npm test` when the project gate is `node test-all.mjs`. Two occurrences → add to the **project** tier (true only here): "Test gate: `node test-all.mjs` — `npm test` is not wired up." One line, with reason, right altitude. Six months later `npm test` gets wired up and the model uses it untold → delete the line.

## When NOT to use

Mid-task rule additions for one-off quirks — finish the task, and only legislate if it recurs. Recording session-specific state — that's `/handoff`, not a rule.
