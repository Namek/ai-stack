# namek-stack

Shared agent skills maintained in Git and linked additively under the **`namek-stack`** namespace (zero file copies, never overwrites existing skills or other `ai-stack` repos).

## Included Skills

Located in `.agents/skills/`:

- **`inspect-code`** — Review local edits, commits, ranges, or branches for bugs, security, spec compliance, architecture, and performance, attributing findings to introduced vs. pre-existing issues.
- **`peer-inspect-code`** — Run `inspect-code` independently across multiple peer models (default 2, parameterizable) via a fresh moderator, merge and deduplicate findings, run a conditional 1-round anonymized discussion only on contradictions or disputed overlaps, and return one unified `inspect-code` report.
- **`triage-review-findings`** — Triage code review findings into full, partial, or rejected actions based on real-world impact, risk/churn, and origin.
- **`handoff-review-findings`** — Send triaged findings to a fixer chat one at a time, independently verify each fix, and track pushbacks.
- **`handoff-plan`** — Hand off an agreed plan or design to another chat in one initial message, independently verify the implementation (with OpenSpec guardrails), and push back until requirements are met.
- **`create-or-update-pr`** — Create a draft pull request or update the current branch's existing PR with concise structured descriptions, screenshots, optional demo videos, and `gh --attach` media uploads.
- **`demo-video`** — Record, prepare, and validate short demo videos across web, desktop native, and mobile apps using platform reference guides, planned burned-in captions, input-method interaction cues, and H.264 MP4 compatibility checks.
- **`finish-pr`** — Prepare an existing PR for merge: archive/sync OpenSpec changes (when applicable), clean up commits and messages, babysit CI until green, and mark the PR ready (without merging).
- **`read-only`** — Explore ideas and answer questions strictly read-only for the current turn (viability, ramifications, pros and cons) without making any modifications.
- **`peer-discuss`** — Run a critical, read-only multi-round discussion across two independent peer subagents (isolated via a fresh moderator; defaults: `medium` effort, 4 rounds; accepts optional peer model names, effort, and round limit) and report a single concise list of actionable issues/points marked as clear recommendations or debatable splits.

## Setup (Git-First, Additive, Zero Copies)

Clone the repository once and run the link script for your OS. Everything is mounted under a single **`namek-stack`** link so it coexists cleanly with your own skills and other teammates’ stacks (even if another repo is also named `ai-stack`).

### Windows (PowerShell — no admin rights needed)

```powershell
$LASTEXITCODE = 1
git clone https://github.com/Namek/ai-stack.git namek-stack
if ($LASTEXITCODE -eq 0) {
    Set-Location .\namek-stack
    if ($?) {
        powershell -ExecutionPolicy Bypass -File .\install.ps1
    }
}
```

### macOS / Linux

```bash
git clone https://github.com/Namek/ai-stack.git namek-stack &&
  cd namek-stack &&
  chmod +x install.sh &&
  ./install.sh
```

### What the script configures (strictly additive)

1. **`~/.agents/skills/namek-stack`** -> `<repo>/.agents/skills`
   Picked up globally by **Codex** (namespaced as `namek-stack:<skill>` via `.claude-plugin/plugin.json` so it won’t shadow your own skills).
2. **`~/.gemini/config/skills.json`** += `{"path": "~/.agents/skills/namek-stack"}`
   Appended non-destructively so **Antigravity** (and all Antigravity instances in **T3 Code**) loads the stack globally without touching your existing `skills.json` entries or `~/.gemini/config/skills/`.
3. **`~/.claude/skills/namek-stack`** -> `<repo>` (when `~/.claude` or `$CLAUDE_CONFIG_DIR` exists)
   Loaded by **Claude Code** as a `@skills-dir` plugin via `.claude-plugin/plugin.json`, exposing `/namek-stack:<skill>` (plus bare `/<skill>` when no other skill claims that name).

**Safety guarantees:**
- Never overwrites or deletes any existing file, folder, symlink, or junction.
- If your `~/.agents/skills` or `~/.claude/skills` directory is itself already a symlink/junction to another repo, the script refuses to write inside it and warns you instead.
- If `~/.gemini/config/skills.json` already exists, only the `"~/.agents/skills/namek-stack"` entry is merged in.

After running the script, start a new thread or run **Restart agent session** in T3 Code to refresh the `$` / `/` skill menus.

## Updating

```bash
git pull
```

Because each provider points at the `namek-stack` directory itself (not per-skill links), **both edits to existing skills and newly added skills** appear automatically after `git pull`—no need to re-run the install script.

## Multiple Profiles / Accounts

- **Multiple Antigravity accounts in T3 Code:** Shared automatically via `~/.gemini/config/skills.json`.
- **Multiple Codex accounts in T3 Code:** Shared automatically via `~/.agents/skills/namek-stack` (works with shadow homes and separate `CODEX_HOME` directories).
- **Multiple Claude Code accounts (`CLAUDE_CONFIG_DIR`):** Run the script once for each extra config directory:
  ```powershell
  .\install.ps1 -ClaudeConfigDir "$env:USERPROFILE\.claude_personal"
  ```
  ```bash
  ./install.sh --claude-config-dir ~/.claude_personal
  ```
- **Multiple OS user profiles on the same machine:** Place the repo in a shared path (e.g. `D:\dev\namek-stack`) and run the install script once from each user profile.

## Uninstalling

Removes only the `namek-stack` links pointing to this repository and removes only the `"~/.agents/skills/namek-stack"` entry from `~/.gemini/config/skills.json`:

```powershell
.\install.ps1 -Uninstall
```

```bash
./install.sh --uninstall
```

If you also installed extra Claude Code profiles, run uninstall once for each extra config directory as well:

```powershell
.\install.ps1 -ClaudeConfigDir "$env:USERPROFILE\.claude_personal" -Uninstall
```

```bash
./install.sh --claude-config-dir ~/.claude_personal --uninstall
```

*(Note: each uninstall invocation also removes the shared `~/.agents/skills/namek-stack` link and Antigravity `skills.json` entry, rather than isolating removal to only the specified Claude profile.)*
