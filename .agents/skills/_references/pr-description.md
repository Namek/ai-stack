# PR description conventions

Shared PR title, body, media, and verification rules for `create-or-update-pr` and `finish-pr`.

## Updating an existing PR

Always verify; edit only when needed:

- **Inspect live state and net diff:** Freshly read the live PR `title` and `body` (`gh pr view`) and compare them against the final net diff `merge-base(origin/<baseRefName>, HEAD)..HEAD`—never audit from conversation memory or commit messages alone (including after any force-push or commit rewrite).
- **Preserve user/manual content:** Keep manually added notes, custom sections, and links intact—do not strip user-authored content to fit the template. Only modify or remove it when factually contradicted/obsoleted or explicitly requested (flag substantial removals, or ask first if unsure).
- **Conditional editing:**
  - **Redraft** agent-written sections (`## Problem`/`## Solution` or `## Why`/`## Changes`, `## Also`, `## Deploy notes`, plus PR title) fresh from the net diff when the implementation approach or scope changed substantially.
  - **Otherwise**, fix only drift, omissions, or leaked earlier-iteration framing and leave accurate content intact. A historical force-push or commit-message-only amendment by itself does not require rewriting an accurate description.

## Retained media policy

Applies to **all** embedded screenshots, CLI captures, and videos regardless of uploader:

- **Match what each asset claims to show:** `Before` media must still depict the prior (`<baseRefName>`) behavior; current/`After` media must depict `HEAD`.
- **Unaffected verified media:** Retain without re-downloading when captions, alt text, adjacent prose/`## Example output`, and the net diff confirm the depicted behavior is unchanged.
- **Affected or uncertain media:** Inspect the asset—or faithfully recapture current/`After` media on `HEAD` directly when recapture is easier than downloading (`Before` media requires `<baseRefName>`).
- **Stale reproducible screenshots and CLI captures:** Re-capture and re-attach (`--attach`); never silently strip them or downgrade an existing CLI screenshot to plain text.
- **Unresolved or contradicted media:** Pause and ask the user whether to re-record/replace or remove stale videos, unreproducible captures, dropped showcased features, or any other contradicted or unresolved media—never leave contradictory media in the PR body. In unattended runs, stop and report unresolved media as a blocked outcome rather than silently keeping or removing it.

## Structure

Omit any optional section that does not apply (never write "None" or "N/A"). Use sections in this order:

1. **Opening pair** — pick the pair that fits the PR:
   - Bug fixes, regressions, or UX/perf issues: `## Problem` (1–3 short sentences describing what is broken or painful) followed by `## Solution`.
   - Features, refactors, infra, chores, or docs: `## Why` (1–3 short sentences explaining the intent first as a short story) followed by `## Changes`.
   - Under `## Solution` / `## Changes`, write 1–6 concise bullets covering the major changes.
2. **`## Also`** *(optional)* — at most 5 short bullets for secondary or cross-cutting work, summarized at a high level (no file/spec name lists or micro-optimization inventories).
3. **`## Deploy notes`** *(optional)* — include only for DB schema migrations, wire-protocol or config/env changes, breaking changes, or required deploy/rollback steps.
4. **`## Demo`** *(or **`## Demos`** for multiple videos; optional — above screenshots)* — include when the PR has demo video(s) (intended for visual or interactive UI changes). Follow [the demo video skill](../demo-video/SKILL.md) for recording, encoding, and validation. When including more than 1 video, give each its own short `### <Label>` subheading (such as `### Before` / `### After` or `### <Flow>`). Directly above each embedded video, write 1–2 short sentences stating the initial state and outcome shown (and explain why if a `Before` clip could not be faithfully reproduced). When updating a PR, apply the retained-media policy above to existing videos (keep accurate videos unless the user asks to replace or remove them; pause and ask when a video is stale or its accuracy is unresolved).
5. **`## Screenshots`** *(optional — for UI or CLI changes)* and/or **`## Example output`** *(optional — for CLI/API changes)*.

## Brevity and writing style

- **Describe the net diff against `<baseRefName>` (cold-reviewer test):** All prose and bullets across `## Problem`/`## Solution`, `## Why`/`## Changes`, `## Also`, `## Deploy notes`, and the PR title must describe the cumulative change from `<baseRefName>` to `HEAD` as if the reader has never seen earlier drafts of this PR:
  - Never frame unchanged `<baseRefName>` behavior as an action (e.g., `"Keep X"` / `"Stay on X"`).
  - Never recount or contrast against discarded earlier PR attempts (e.g., an abandoned approach or shim that never existed on `<baseRefName>`). Concise architectural trade-offs are fine only when they make sense to a cold reviewer without assuming knowledge of earlier drafts.
  - Never list incremental review-round fixes to PR-introduced code—fold them into the owning feature bullet or omit routine hardening, and reserve `## Also` for genuine secondary or cross-cutting net changes against `<baseRefName>`.
- Keep each bullet to 1–2 lines (about 25 words max). Describe user-facing capabilities or architectural outcomes—not exhaustive lists of buttons, ratios, durations, character limits, CSS tweaks, or schema versions (put migration details in `## Deploy notes`). Avoid nested parentheticals.
- Do not mention validation or test-run results. When the PR adds or meaningfully expands test coverage against `<baseRefName>`, state the verified count and kind (no test list or details) as the final bullet of `## Also` (or of `## Solution` / `## Changes` when `## Also` is omitted)—distinguishing newly added tests from updated/rewritten suites without inferring new-test counts from suite totals, and skipping incidental test edits.
- Bold complete domain terms introduced by the implementation (for example, **dataset identity**, not just **identity**). Limit bolding to core new concepts (typically 2–5 per PR); do not bold existing concepts whose behavior changed or minor UI controls.
- Use backticks for code, routes, commands, and config keys—not for ordinary UI labels or button names.
- Write numbers as digits, not words (e.g., `6 tests`, not `six tests`).

## Screenshots and CLI output

- Follow any repo-local UI verification or capture guide when taking screenshots.
- For visual changes to existing screens, include before-and-after screenshots in a comparison table.
- For new screens, show only distinct key screens. Skip popovers, toggles, or intermediate states already covered by demo video(s), and do not duplicate an image already used in before-and-after.
- Arrange multi-image galleries in compact 2-column tables rather than full-width stacks; for labeled multi-row galleries, stack separate 2-column tables with header cells (`| Label A | Label B |`) instead of bold pseudo-headers.
- When total screenshots exceed 6 (the threshold for collapsing extras, not a hard visible cap), keep before-and-after pairs, flagship new screens, mobile screenshot(s) (when applicable), and the other-theme screenshot(s) visible, and wrap secondary or variant galleries in `<details><summary>More screenshots (N)</summary>` with a blank line after `</summary>` so GitHub renders Markdown tables inside it.
- When the app supports multiple themes, use Dark theme by default for all screenshot cases and include 1 screenshot of the most common case at the end for each additional theme (such as Light theme).
- For responsive web UIs, use desktop as the primary viewport and also include at least 1 mobile-resolution screenshot (e.g. ~390px wide, Dark theme when themed) of the main changed or new screen—adding more mobile views (or mobile before-and-after) when the PR specifically changes responsive/mobile layout.
- Omit capture provenance (commit SHAs, viewport pixel sizes) unless directly relevant (such as a responsive-breakpoint fix).
- For new or changed user-visible CLI commands, flags, prompts, or output, proactively capture and attach a terminal/CLI screenshot demonstrating the change alongside or under `## Screenshots` / `## Example output`; reuse existing captures verified accurate under the retained-media policy above.
- Concise copyable CLI commands or output under `## Example output` may accompany—never replace—a CLI screenshot.
- For API changes (including mixed UI/CLI + API PRs), show concise example commands and output under `## Example output`.
- Skip new screenshots when there is no user-visible UI or CLI change.

## Attaching media and editing the PR

- Upload screenshots and demo videos with `gh pr create --draft --body-file <file> --attach ...` or `gh pr edit <number> --body-file <file> --attach ...`: reference local paths in `--body-file` (such as `![alt](./after.png)` for images and `![](./demo.mp4)` for videos) and pass each path via `--attach` so `gh` uploads them to GitHub `user-attachments` and rewrites the links inline. Prefer `gh` over host PR tools when uploading local media attachments or rewriting `--body-file` links.
- When updating an existing PR with `gh pr edit <number>`, pass **only** the flags for fields that actually changed (`--title`, `--body-file`, or both)—do not pass `--body-file` when only the title needs updating, but replacing existing media via `--attach` always requires `--body-file` to swap out the stale URL (otherwise `gh pr edit --attach` appends instead of replacing).
- When rewriting the body via `--body-file`, keep existing `user-attachments` image/video URLs verbatim for every attachment retained under the retained-media policy above so `gh pr edit` does not drop them.
- Do not pass `#alt` text for videos (videos render as players without alt text).
- Before uploading screenshots or videos, verify they contain no secrets, credentials, private notifications, or sensitive data.
- Never commit PR screenshots or demo videos to git.
- Write `--body-file` as UTF-8 without a BOM and verify the rendered GitHub Markdown formatting (tables, line breaks, and rewritten attachment URLs) with `gh pr view` after creating or editing.
