---
name: verify-before-done
description: Definition of done — run before saying "done", "fixed", "implemented", "should work now", before committing, and before ending any task that changed code, config, or data. Proof over assertion.
---

# verify-before-done

The rule: **run what can be run.** A claim about behavior that wasn't observed is a guess wearing a status report.

## Checklist

1. **Exercise the change itself**, not just the suite around it. If you added a flag, invoke the flag. If you fixed a crash, reproduce the input that crashed. Green tests that never execute your code path prove nothing about it.
2. **Run the project's own gate.** Find it in this order: project CLAUDE.md → `package.json` scripts (`test`, `verify`, `lint`) → CI workflow files (`.github/workflows/*`). Run what CI will run, so CI can't surprise you.
3. **Check the blast radius.** Name what else consumes the thing you changed (grep for its callers/importers) and check the most likely breakage — one honest check beats zero.
4. **Report in three parts:** what changed (files + behavior), what was verified (command + observed result, paste the evidence), what remains uncertain (by name — "untested on Windows paths", "assumes tracker file exists"). An empty third part is rare and suspicious.
5. If something can't be run here (no credentials, no browser, wrong OS), say **"unverified: <reason>"** — never let it silently join the verified pile.

## Worked example

Change: fixed a path bug in a PDF generator. Bad report: "Fixed the path handling, should work now." Good report: "Changed `join(dir, name)` to `fileURLToPath` handling in generate-pdf.mjs:42. Verified: `node generate-pdf.mjs output/cv.html output/cv.pdf` exits 0 and writes the PDF (previously threw ENOENT). Full suite: 0 failed. Unverified: behavior on Windows drive-letter paths — no Windows box here." Note the command was run with the script's real usage (`<input.html> <output.pdf>`) — a verification report citing a command that doesn't run is worse than none, so paste the command from your shell, never from memory.

## When NOT to use

Nothing changed (pure Q&A) — nothing to verify. Judging a diff's quality and structure rather than proving it works — that's `review-standards` (they compose: verify first, then review the diff). Everything else that touched a file goes through this, including "trivial" one-liners; one-liners with confident authors are where regressions live.
