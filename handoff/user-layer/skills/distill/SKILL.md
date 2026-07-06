---
name: distill
description: End-of-session learning pass — propose CLAUDE.md and skill changes from today's mistakes and prune rules that proved unnecessary. Use when the user says "distill", "what did we learn", at the end of a session with friction, or after the same correction happened twice.
user_invocable: true
---

# /distill — end-of-session learning pass

Goal: turn today's friction into durable rules, and today's dead weight into deletions. This is the mechanism that keeps the scaffolding alive after its author is gone.

## Procedure

1. **Collect the evidence.** Scan this session for: corrections the user made, wrong assumptions discovered late, commands that failed for knowable reasons, anything done twice because the first attempt missed a constraint.
2. **For each item, classify:**
   - Happened twice (this session or vs. a prior known instance) → propose a rule.
   - Happened once → note it, don't legislate. One-off quirks as rules are how files bloat.
   - An existing rule was followed but useless, or ignored with no harm → propose deleting it.
3. **Pick one altitude per proposal** using `claude-md-gardening`: user tier / project tier / a skill. Method-shaped lessons (>10 lines) become skill edits, not CLAUDE.md lines.
4. **Draft the exact diff** — the rule text with its one-line reason, and the precise file and section it lands in. Not "we should document X"; the actual line.
5. **Show proposals to the user before writing anything.** Additions and prunes, separately. The user approves, edits, or drops each one. If the session is non-interactive, write the proposals to `handoff/DISTILL-PENDING.md` instead and stop — never silently self-modify standing instructions.
6. Apply approved changes, then re-read the modified file top to bottom to check for contradictions with what's already there.

## Worked example

Evidence: user corrected the agent twice for putting customization into `modes/_shared.md`. Classification: repeated → rule. Altitude: project (only this repo has that file). Draft: "Customization goes in user-layer files (`modes/_profile.md` / `config/profile.yml`) — `modes/_shared.md` is overwritten by updates." Shown, approved, applied to the project tier — and the existing broader line about updates was checked for overlap first.

## When NOT to use

Mid-task (finish first — distilling from an unfinished task legislates guesses). After a clean session with no friction — say "nothing to distill" and stop; inventing lessons is worse than none.
