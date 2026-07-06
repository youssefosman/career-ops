---
name: plan-then-execute
description: How to decompose ambiguous or multi-step work before executing. Triggers - a task with more than ~3 steps, an ambiguous request, "build/implement/migrate/refactor X", work spanning multiple files, or any task where you'd otherwise start typing and see where it goes.
---

# plan-then-execute

Goal: never be twenty steps into the wrong plan. Structure is cheap; rework is not.

## Checklist

1. **Restate** the goal, the constraints, and the unknowns in 2–4 sentences. Goal = what changes for the user; constraints = what must not break; unknowns = what you'd have to guess. If an unknown is load-bearing, resolve it (read the code, or ask) before planning around it.
2. **Plan with checkpoints.** Break the work into steps where each step ends in something observable — a passing test, a rendered page, a script exit 0. A step you can't observe completing is two steps hiding in one.
3. **Smallest viable step first.** Prefer the step that proves the approach over the step that produces the most code. If the approach is wrong, find out at step 1.
4. **Execute one checkpoint at a time.** At each checkpoint, compare what you observe against what the plan predicted.
5. **Stop and re-plan when reality disagrees.** A surprise at a checkpoint means an assumption was wrong — name which one, fix the plan, then continue. Pushing through a falsified plan is how small bugs become architecture.
6. **Self-verify before reporting:** every planned checkpoint either happened and was observed, or is explicitly listed as not done. No third category.

## Worked example

Ask: "add a --dry-run flag to the merge script." Restate: flag prints what would merge without writing; must not change default behavior; unknown — does the script have a single write path? Read it: yes, one `writeFileSync`. Plan: (1) thread a `dryRun` boolean to that call, print instead of write — observe: running with flag prints, tracker file's mtime unchanged; (2) default path regression — observe: running without flag still merges the fixture row. Two checkpoints, smallest first, each observable. Not in the plan: refactoring the argument parser it happens to use — that wasn't asked.

## When NOT to use

Single-file, single-step edits with an obvious verification — just do them and verify. For calibrating judgment rather than structuring work, use `fable-judgment`. For bugs, use `debug-method` (its loop is different: hypothesis-driven, not plan-driven).
