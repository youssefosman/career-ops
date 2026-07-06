---
name: career-ops-remote-session
description: Operating this repo in a remote/ephemeral Claude Code container (claude.ai/code web sessions, GitHub-triggered sessions) - use when running in a cloud container, when Playwright cannot launch or downloads are blocked by a proxy, when npm install exits 1, or when user data (cv.md, profile) is unexpectedly missing.
---

# career-ops-remote-session

Remote sessions run in an isolated, ephemeral container: the repo is cloned fresh, `~/.claude` is recreated from scratch, and the container is reclaimed after inactivity. Three consequences drive everything below.

## 1. This clone has NO user data — by design, not by accident

The standard personal files (`cv.md`, `config/profile.yml`, `modes/_profile.md`, `portals.yml`, the tracker/pipeline files under `data/`, `reports/*.md`) are gitignored — specific files, not whole directories — and an upstream CI workflow (`.github/workflows/no-user-data.yml`) blocks them at PR time. Note the real guarantee: gitignore is advisory and the PR gate doesn't see direct pushes — so check before committing anything personal. The files exist only on the user's local machine.

Therefore, in a remote session: **do not** run onboarding to "fix" the missing files, **do not** generate CVs/cover letters/evaluations from memory of who the user is (the Source-of-Truth Boundary in CLAUDE.md forbids it — if the data isn't in an in-scope file or pasted into this conversation, it doesn't exist), and **do not** commit any personal data the user pastes (use it in-session; gitignore protects the standard paths, but check before committing anything new). Remote sessions are for system maintenance, code changes, and update work — that's the reason they're data-blind.

## 2. Playwright: the pinned browser isn't here — shim it, never download

The proxy blocks `cdn.playwright.dev` (403 "host not permitted", as of 2026-07-06 — re-verify via the provenance section), so `npx playwright install` fails here; don't retry downloads, shim instead. A Chromium IS pre-installed at `$PLAYWRIGHT_BROWSERS_PATH` (`/opt/pw-browsers`), but usually an older build than the repo's pinned playwright expects, and with a different directory layout. Fix by shimming the expected version onto the installed one:

```bash
# 1. Find the build number playwright wants (run any playwright script and read
#    the error: "Executable doesn't exist at /opt/pw-browsers/chromium_headless_shell-<N>/...")
N=1228   # <- replace with the number from the error
mkdir -p /opt/pw-browsers/chromium-$N/chrome-linux64 /opt/pw-browsers/chromium_headless_shell-$N/chrome-headless-shell-linux64
ln -sf /opt/pw-browsers/chromium-1194/chrome-linux/chrome /opt/pw-browsers/chromium-$N/chrome-linux64/chrome
ln -sf /opt/pw-browsers/chromium_headless_shell-1194/chrome-linux/headless_shell /opt/pw-browsers/chromium_headless_shell-$N/chrome-headless-shell-linux64/chrome-headless-shell
touch /opt/pw-browsers/chromium-$N/INSTALLATION_COMPLETE /opt/pw-browsers/chromium_headless_shell-$N/INSTALLATION_COMPLETE
# 2. Verify:
node -e "const {chromium}=require('playwright'); chromium.launch().then(b=>{console.log('OK',b.version());return b.close()})"
```

The `-1194` source dirs are what shipped in the container on 2026-07-06; `ls /opt/pw-browsers/` to confirm the current number before pasting. The inner layout differs between generations (`chrome-linux/` old vs `chrome-linux64/` new) — that's why plain directory symlinks aren't enough. The shim dies with the container; redo it each session that needs a browser.

## 3. npm, git, and survival

- **Install deps:** `PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1 npm install --ignore-scripts` — exits 0, deps load. Plain `npm install` exits 1 here because the repo's postinstall runs `npx playwright install`, which hits consequence 2. Verify: `node -e "require('js-yaml'); require('playwright')"`.
- **Push early, push often.** The container is reclaimed on inactivity; unpushed commits die with it. Commit and push after each completed phase of work, not at the end.
- **Never push to `main`** — branch protection requires PRs. Use the session's designated `claude/...` branch.
- **TLS/proxy errors** (403/407 from tools): the outbound proxy is mandatory; CA bundle at `/root/.ccr/ca-bundle.crt`, diagnostics at `curl -sS "$HTTPS_PROXY/__agentproxy/status"`. Never disable TLS verification.

## When NOT to use

Sessions on the user's local machine: user data is present, `npx playwright install chromium` works, and none of the shims apply. For update procedure, use the sibling skill `career-ops-fork-maintenance`.

## Provenance (facts dated 2026-07-06; re-verify)

- Proxy blocks playwright CDN: `curl -sI https://cdn.playwright.dev 2>&1 | head -3`
- Preinstalled browsers: `ls /opt/pw-browsers/`
- No user data in git: `git ls-files | grep -E "^(cv\.md|portals\.yml|config/profile\.yml)$"` (expect empty)
