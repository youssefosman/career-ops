---
name: career-ops-fork-maintenance
description: Decision-gated runbook for updating and maintaining this career-ops fork - use when running "update career-ops", /career-ops update, update-system.mjs, when scripts crash with ERR_MODULE_NOT_FOUND after an update, when tests fail post-update, or when deciding where a change must live to survive updates.
---

# career-ops-fork-maintenance

This repo is **youssefosman/career-ops**, a fork of **santifer/career-ops**. `node update-system.mjs apply` overwrites an explicit manifest (`SYSTEM_PATHS` in `update-system.mjs`) with upstream's versions via `git checkout FETCH_HEAD -- <path>`, then auto-commits. Everything in this skill was learned the hard way during the v1.2.0 → v1.17.0 update on 2026-07-06.

## The one rule that decides where things live

A file survives updates if it is outside `SYSTEM_PATHS` (strong: also list it in `USER_PATHS` to arm the updater's safety check) — or, more fragile, if it sits inside a SYSTEM_PATHS directory under a name upstream doesn't ship: git's pathspec checkout only overwrites upstream-owned names, which is how the two `career-ops-*` project skills survive inside `.claude/skills/`, and it breaks the day upstream ships a same-named directory. The standard user-data files (`cv.md`, `config/profile.yml`, `modes/_profile.md`, `portals.yml`, the tracker/pipeline files under `data/`, `reports/*.md`) are safe and also gitignored — but the ignore rules name specific files, not whole directories, so check `git check-ignore <file>` before committing anything new under `data/` or `reports/`. Judgment scaffolding lives in `handoff/` and `.claude/agents/` (both outside SYSTEM_PATHS and inside USER_PATHS) and in the `## Local additions` section of `CLAUDE.md` (inside the blast radius, but its restore procedure is legislated in `modes/update.md` Step 4). Never hand-edit any other system-layer file to customize behavior — the next update silently reverts it.

## Update runbook (decision gates)

Follow `modes/update.md` for the interactive flow (it handles preview, confirmation, and saving/restoring CLAUDE.md local additions). These gates cover what it doesn't:

1. **Before apply:** `PRE_UPDATE_REF=$(git rev-parse HEAD)`. The v1.17+ updater creates a timestamped backup branch per run, but the ref capture is free and works under every updater version (the old v1.2 updater reused one branch name — that trap already bit once).
2. **Apply:** `node update-system.mjs apply`. Expect: "Update complete", an auto-commit, `VERSION` showing the new version (a trailing `# x-release-please-version` comment in VERSION is normal upstream noise, not corruption).
3. **Gate — self-update gap (historical at v1.17+, keep checking anyway).** The v1.17+ updater re-execs the fetched updater and merges the remote manifest, so new upstream files should arrive in one pass; the v1.2 updater didn't, which is how the 2026-07-06 update left ~174 stale paths. The symptom can still recur if apply crashes mid-run or an older updater is in play. Run `node test-all.mjs`. If you see `ERR_MODULE_NOT_FOUND` or "Missing system file": run `node update-system.mjs apply` a SECOND time (pass 2 runs the freshly-updated updater). If pass 2 itself crashes on a missing module (seen once: `scaffolder/bin/skill-entrypoints.mjs`): sync manually — run from the repo root (`node -e` evaluates as CommonJS regardless of the repo's ESM `"type"`, so `require` works):
   ```bash
   node -e "
   const {execSync}=require('child_process');
   const src=require('fs').readFileSync('update-system.mjs','utf8');
   const paths=[...src.match(/const SYSTEM_PATHS = \[([\s\S]*?)\];/)[1].matchAll(/'([^']+)'/g)].map(x=>x[1]);
   for(const p of paths){try{execSync('git checkout FETCH_HEAD -- '+JSON.stringify(p),{stdio:'pipe'})}catch{}}
   console.log('synced', paths.length, 'paths')"
   ```
   **Any second apply or manual sync resets `CLAUDE.md` again** (it's in the manifest) — redo the `modes/update.md` Step 4 save/restore of the Local additions around it, then re-run `bash handoff/verify-scaffolding.sh`.
3a. **Gate — fork USER_PATHS revert.** `apply` overwrites `update-system.mjs` itself, which drops the fork-local `USER_PATHS` entries (`'handoff/'`, `'.claude/agents/'`). Symptom: `validate-system-paths-coverage.mjs` fails listing `handoff/*` files as a "coverage gap" and suggests adding them to SYSTEM_PATHS — **do NOT follow that suggestion** (SYSTEM_PATHS would let updates overwrite the judgment layer). Instead re-add the two entries to the `USER_PATHS` array in `update-system.mjs`, commented as fork-local. `bash handoff/verify-scaffolding.sh` detects this state and reminds you.
4. **Gate — gitignore drift.** `.gitignore` is deliberately NOT in the manifest. If test-all complains about ignore rules (e.g. "Real session file is NOT gitignored"): `diff <(git show FETCH_HEAD:.gitignore) .gitignore` — if upstream is a strict superset (it was in 2026-07), take it: `git checkout FETCH_HEAD -- .gitignore`. If you have local-only lines, merge by hand instead.
5. **Gate — dependencies.** `npm install` (local machine). In remote containers use `PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1 npm install --ignore-scripts` — see the `career-ops-remote-session` skill for why.
6. **Verify, all four, in order:** `node doctor.mjs` (expect only missing-user-data issues on a data-less clone) → `node test-all.mjs` (expect 0 failed) → `bash handoff/verify-scaffolding.sh` (expect "scaffolding intact"; if it reports the CLAUDE.md section missing, restore it per `modes/update.md` Step 4 or from git history) → `git status -sb` (expect clean; apply auto-commits).
7. **Commit any manual fixes** with a message naming which gate fired, then push. Rollback if needed: `node update-system.mjs rollback` (restores manifest paths from the backup branch — remember gate 1's caveat).

## Known wrong paths — fenced off

- **Do not** "fix" post-update breakage by editing system-layer `.mjs`/mode files by hand — diagnose which gate above fired instead. Hand-fixes get silently reverted next update, and CI runs upstream's tests against your edits. (If it's a genuine upstream bug, contribute it upstream: issue first, then PR — see `CONTRIBUTING.md`.)
- **Do not** push update commits directly to `main`. Upstream documents branch protection; whether this fork has it configured is unverified — use a branch + PR either way so the update diff stays reviewable.
- **Do not** conclude "update OK" from a clean `git status` — apply auto-commits, so a broken state also looks clean. Only gate 6 counts.

## When NOT to use

Day-to-day job-search work (evaluations, PDFs, scanning) — the `career-ops` skill routes those. Remote-container quirks — sibling skill `career-ops-remote-session`.

## Provenance (re-verify before trusting, facts dated 2026-07-06 @ v1.17.0)

- Blast radius: `grep -A200 "SYSTEM_PATHS = \[" update-system.mjs` (174 paths at v1.17.0)
- `handoff/` and `.claude/agents/` outside manifest: same grep — confirm absent
- Update status: `node update-system.mjs check`
- Upstream remote: `grep CANONICAL_REPO update-system.mjs`
