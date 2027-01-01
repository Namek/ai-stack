---
name: sync-stack
description: Sync and update the local namek-stack repository from upstream without modifying or removing local changes. Use when explicitly asked to check for or pull updates to namek-stack.
---

# Sync stack

Update the local `namek-stack` clone from upstream safely and non-destructively.

## Procedure

1. Run the sync script (using the installed path below, or the sibling [scripts/sync.ps1](scripts/sync.ps1) / [scripts/sync.sh](scripts/sync.sh) if running inside an unlinked checkout). Pass `-Force` / `--force` **only** when the user explicitly asks to sync or check for updates now; **omit** it for automatic session-start checks so the 6h `.git/FETCH_HEAD` cache applies:
   - **Windows (PowerShell):**
     ```powershell
     powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.agents\skills\namek-stack\sync-stack\scripts\sync.ps1" -Force
     ```
   - **macOS / Linux:**
     ```bash
     bash "$HOME/.agents/skills/namek-stack/sync-stack/scripts/sync.sh" --force
     ```
2. Never discard, stash, reset, clean, or overwrite local changes in the `namek-stack` repository. The sync script only fast-forwards when the repo is clean on its default branch and strictly behind upstream.
3. Relay the script output concisely to the user:
   - If updated and new skills were added, note that a new session / restart is needed for `$` / `/` skill menus to pick them up.
   - If auto-pull was skipped because local changes, a non-default branch, or diverged commits are present, report the reason and repo path without modifying the working tree.
