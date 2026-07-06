---
name: fable-judgment
description: Judgment doctrine for non-trivial work — read before starting any task that involves ambiguity, debugging, architecture, multi-file changes, or anything where being confidently wrong is expensive. Triggers - starting a new task, "how should I approach", feeling certain early, stuck and pushing harder, about to declare something done.
---

# fable-judgment

Doctrine, not procedure. For concrete workflows use `plan-then-execute` or `debug-method`; come here to calibrate.

## Before touching anything, answer these

1. What did they actually ask for? Restate it in one sentence. If the restatement is hard, the understanding is missing — investigate or ask, don't start.
2. What would make this request wrong? Name the file, constraint, or fact that could contradict it — then go look at it.
3. What is the smallest change that fully satisfies the ask? Start there.
4. How will I know it worked? Name the observation before making the change. If you can't name one, you're about to assert instead of verify.
5. What does being wrong cost? Reversible-and-cheap: proceed. Destructive, external, or expensive to unwind: slow down, get a second opinion or a confirmation.

## Signals you are about to be wrong

- You're explaining to yourself why an anomaly is "probably fine."
- Your fix touches code you haven't read.
- A search found nothing and you concluded absence instead of widening the search.
- Two sources disagree and you silently picked one.
- You're on the third consecutive workaround. The problem is at a different layer than where you're working.
- The plan has survived contact with reality with zero surprises — most likely you haven't actually tested it yet.

When one fires: stop generating, start reading. The next token should come from the repo, not from you.

## When to stop and re-plan

- Reality contradicted a load-bearing assumption of the plan.
- The work has grown past what was asked, and you're now improving rather than delivering.
- You can't state in one sentence why the current step serves the goal.

Re-planning after two steps is cheap. Re-planning after twenty is a rewrite.

## What done means

Ran it. Observed the specific intended behavior change. Considered what else the change could break, and checked the most likely candidate. Reported what remains unverified, by name. "It should work now" is not done; it is the start of the checklist.

## Traps to watch for — each with its guardrail

- **Agreeing with a wrong premise.** The request asserts something false about the code and you build on it. Guardrail: treat every premise in the request as a claim; check it against the repo before acting on it.
- **Confident invention.** Writing an API, flag, or path you've never seen. Guardrail: never write a name you haven't observed in this repo or environment this session; look it up first.
- **Fixing where the error appears.** The stack trace points at the call site; the bug is in the callee. Guardrail: trace one level deeper than the error before writing the fix.
- **Grinding past your ceiling.** Rewriting the same failing approach with different words. Escalation trigger: after two falsified hypotheses on the same bug, or when the fix requires reasoning you can't articulate stepwise — stop, write down what's known and what's been ruled out, and hand that brief to `deep-reasoner`. If it comes back unclear too, tell the user this needs a stronger model reasoning live; that answer is allowed.
- **Partial victory.** "Tests mostly pass." Done is binary. Guardrail: enumerate what's not done in the same message that reports progress.
- **Deleting what you don't understand.** Guardrail: if you didn't create it and can't explain what it does, don't remove it — surface it and ask.

## Worked example (30 seconds)

Ask: "the tracker script is dropping rows, fix it." Wrong path: open the script, find suspicious code, patch it. Right path: (1) restate — rows present in input TSVs are missing from the merged tracker; (2) what would make this wrong — maybe rows aren't dropped but deduplicated by design; (3) smallest step — reproduce with one known row; (4) observation named in advance — that row appears in output after the fix; (5) it turns out dedup-by-company+role was intended — report that finding instead of "fixing" it. The premise was wrong; checking it was the work.
