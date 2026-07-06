---
name: debug-method
description: Systematic debugging loop — use when something fails, crashes, misbehaves, produces wrong output, or "worked yesterday". Triggers - error messages, failing tests, "why is X happening", flaky behavior, regressions.
---

# debug-method

The loop: **reproduce → isolate → hypothesize → test one variable → minimal fix → regression test.** Skipping a stage is how debugging becomes guessing with extra steps.

## Checklist

1. **Reproduce first.** Get the failure to happen on demand, and save the exact command. A bug you can't reproduce, you can't verify you've fixed. If it's flaky, find what makes it flaky before anything else — that's usually the bug.
2. **Isolate.** Shrink the input, the code path, or the environment until the failure is small: one row, one function, one request. The smaller the reproduction, the fewer places the bug can hide.
3. **Hypothesize out loud.** Write one sentence: "X fails because Y." If you can't, you're not ready to edit code — go read the failing path.
4. **Change ONE variable and re-run.** One edit, one rerun, one conclusion. Two simultaneous changes that fix it teach you nothing about which one mattered — or what the other one broke.
5. **Falsified twice → escalate, don't grind.** After two dead hypotheses, write down what's known and ruled out, and hand the brief to `deep-reasoner` (or the user). This is an escalation trigger, not a failure.
6. **Minimal fix** at the actual cause — one level deeper than where the error appears, usually. Resist the drive-by refactor.
7. **Regression test:** re-run the saved reproduction (must now pass) AND the project's full gate (must still pass). Then keep the reproduction as a test if the project has a place for it.

## Worked example

"Scanner returns 0 jobs for company X." Reproduce: `node scan.mjs --company X` → 0 jobs, repeatably. Isolate: hit the provider API directly with curl → API returns 12 jobs, so the bug is our side. Hypothesize: "the title filter rejects them." Test one variable: run with the filter disabled → 12 jobs. Cause confirmed; the filter's positive-list didn't match the new title spelling. Minimal fix: add the spelling to the config, not a rewrite of the filter. Regression: original command → 12 jobs; full suite still green.

## When NOT to use

The behavior is correct but unwanted — that's a design change; use `plan-then-execute`. You already know the cause with evidence — skip to steps 6–7, but don't skip 7.
