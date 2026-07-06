---
name: handoff
description: Write a resume-cold session summary so a fresh session (any model, zero context) can pick up exactly where this one stopped. Use at the end of a work session, before context runs out, when switching machines/models, or when the user says "handoff", "wrap up", "save state".
user_invocable: true
---

# /handoff — resume-cold summary

Goal: the next session should reach full speed from this document alone, without re-deriving anything. Write for a reader who was not here.

## Procedure

1. Write the summary to `handoff/SESSION.md` in the repo root's `handoff/` directory (create it if missing). Overwrite the previous one — git history keeps old versions; stale duplicates are worse than none.
2. Structure it exactly as:
   - **State**: what is done and verified (with the verifying command), what is in progress, what is untouched. Facts, not narrative.
   - **Decisions made**: each with its one-line rationale — the next session must not re-litigate these without new information.
   - **Next steps**: ordered, first step concrete enough to start cold ("run X, expect Y").
   - **Open questions**: things only the user can answer, and things that need investigation, separately.
   - **Gotchas hit**: anything that cost more than ten minutes this session, with the fix or workaround found.
3. Ground truth pass: every command, path, and claim in the summary must be re-checked against the repo as you write it — a handoff with a wrong path poisons the next session's first hour.
4. Commit it (message: `docs: session handoff YYYY-MM-DD`) so it survives ephemeral environments. Push if a remote branch exists.
5. Self-verify: could a stranger execute "Next steps" step 1 without asking you anything? If not, it isn't concrete enough yet.

## When NOT to use

Mid-task state you'll resume within the same session — just keep working. Durable behavioral rules — those go through `claude-md-gardening` / `/distill`, not the handoff file.
