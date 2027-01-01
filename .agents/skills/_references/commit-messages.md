# Commit message conventions

Shared commit message rules for skills creating, reviewing, or cleaning up commits.

## Subject line

- **Format:** `type(scope): imperative summary`, where `(scope)` is optional.
- **Scopes:** Use a scope for a specific area when useful; nested areas use `/` (for example, `dashboard/timeline`, `dashboard/ws`).
- **Types:** `feat`, `fix`, `refactor`, `perf`, `docs`, `test`, `ci`, `build`, `deps`, `ai`, `chore`, `style`, `revert`.
- **Type boundaries:**
  - `feat` — new feature or feature change.
  - `fix` — bugs in software features **only** (never for CI, tests, build/dev scripts, or docs).
  - `test` — when **only** tests are added or changed.
  - `ai` — skills and other agent configuration (`AGENTS.md`, skills, OpenSpec skill refreshes).
  - `style` — reformatting, whitespace, and formatting-only changes.
  - `refactor` — **only** when behavior is unchanged; name the intended structural outcome in the subject.
  - `perf` — name the optimization and why it improves performance; include concrete before→after measurements (and the fixture/workload) when available.
- Keep subjects specific and imperative.

## Commit body

- Small, single-purpose commits (`style`, `ai`, simple fixes, tests, or docs) stay subject-only unless brief context is genuinely needed—do not rewrite an existing commit just to strip a short, useful body.
- Larger feature or fix commits (especially combined code + OpenSpec archive/sync commits) include 1–3 concise prose paragraphs (or a short bullet list for distinct mechanisms) explaining what changed and why.
- When writing or amending a commit body, frame it relative to its parent commit for a cold reader viewing that commit's diff—never relative to earlier abandoned drafts or review iterations in the branch/thread (avoid framing unchanged parent behavior as a change such as `Keep X`, or referencing discarded approaches that never existed on the parent commit).
- For `perf` commits, detail what changed, why it reduces cost, and measured before→after improvements when available.
- When a commit combines implementation with OpenSpec archive/sync, close the body with a short line noting the synced specs and archived change (e.g., `Sync the affected specs and archive <change-name>.`).
- When an OpenSpec archive/sync is its own commit (following the code commit), use `docs(spec): archive <name>` or `docs(openspec): sync and archive <name>`.

## Hygiene

- Do not add `Co-Authored-By` trailers.
- Do not leave WIP, fixup, or temporary checkpoint commits.
- Never commit screenshots or other verification/evidence artifacts unless explicitly requested.
