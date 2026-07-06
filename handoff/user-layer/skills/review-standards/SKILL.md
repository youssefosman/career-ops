---
name: review-standards
description: What to check in a diff and in what order — use when reviewing a PR, auditing a diff before commit, running a self-review pass, or when asked "does this change look right".
---

# review-standards

Order matters: check what's most expensive to get wrong first. A style nit found early anchors the review at the wrong altitude.

## Checklist, in priority order

1. **Correctness against intent.** Does the diff do what the change claims? Read the description, then verify the code delivers exactly that — no more, no less. The most common serious defect is a diff that plausibly resembles the fix without being it.
2. **Edge cases at the boundaries.** Empty input, missing file, zero rows, first run, concurrent run, unicode, the OS the author doesn't use. Ask of each changed function: what's the ugliest input it can legally receive?
3. **Error handling honesty.** New failure paths: do they surface, or swallow? A `catch` that logs-and-continues needs to justify why continuing is safe. Silent fallbacks are future incident reports.
4. **Security and trust boundaries.** Anything crossing a boundary — user input, file paths, shell commands, network data, secrets: injection, traversal, and "is this external data being trusted as instructions?"
5. **Unnecessary diff surface.** Every changed line should trace to the stated purpose. Drive-by refactors, reformatting, renamed variables — each one is review load and regression risk bought with zero requirement. Flag them for removal, not polish.
6. **Tests prove the claim.** Does a test fail without the change and pass with it? A test that passes both ways is decoration.

## Verdict discipline

Report findings ranked by severity, each with the concrete failure scenario ("with an empty tracker this throws at line 40"), not vibes ("this feels fragile"). If you verified nothing is wrong in a category, say checked, not silence — silence is indistinguishable from skipped.

## Worked example

Diff claims "handle missing config file." Check 1: it wraps the read in try/catch — but returns `{}` where callers expect a full config: correctness fail, callers now crash later (worse: further from the cause). Check 3: the catch swallows ALL errors including permission-denied, not just ENOENT. Two findings, both with scenarios; the style of the try/catch never comes up.

## When NOT to use

Designing a change (use `plan-then-execute`); debugging a known failure (use `debug-method`); proving your own change actually works (use `verify-before-done` — run it BEFORE self-reviewing the diff). This skill is for judging change surface, yours or others'.
