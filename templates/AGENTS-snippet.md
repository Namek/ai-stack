## namek-stack

At session start, check `~/.agents/skills/namek-stack` and relay any output:
1. **If missing:** Clone `https://github.com/Namek/ai-stack.git` to `~/.agents/repos/namek-stack` only if absent (if present, reuse only a verified `Namek/ai-stack` checkout; on conflict, stop and report). From its root run `powershell -ExecutionPolicy Bypass -File .\install.ps1` (Windows) or `bash install.sh` (macOS/Linux).
2. **Sync:**
   - Windows (PowerShell): `powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.agents\skills\namek-stack\sync-stack\scripts\sync.ps1"`
   - macOS/Linux: `bash "$HOME/.agents/skills/namek-stack/sync-stack/scripts/sync.sh"`
   - If the script is absent, run `git pull --ff-only` in the linked repo only when clean on `main`; otherwise report and skip.

For shared workflows (commits, PRs, OpenSpec), follow `~/.agents/skills/namek-stack/_references/conventions.md`.
