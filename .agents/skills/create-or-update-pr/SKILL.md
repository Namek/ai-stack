---
name: create-or-update-pr
description: Create a draft pull request or update an existing one for the current branch using concise structured descriptions, screenshots, optional demo videos, and gh media attachments. Use whenever creating, drafting, or updating a pull request (implicitly or explicitly).
---

# Create or update PR

Create a draft pull request or update the existing pull request for the current branch.

- When creating commits as part of preparing or updating a PR, follow [Commit message conventions](../_references/commit-messages.md).
- For finishing an existing PR (archiving/syncing OpenSpec, cleaning commit history, babysitting CI, and marking ready for merge), use `finish-pr` instead.

## Decide whether to create or update

1. **Use calling context first:** If the conversation already identifies the target PR (or the user names a PR number/URL), update that PR. If the user explicitly asks to open a new PR (for example, against a different base branch), follow that intent unless an open PR already exists for the same head and base.
2. **Check the current branch in a fresh context:** Resolve the branch with `git branch --show-current`.
   - If you need to create a branch first, give it a short descriptive name and never apply a `codex/` or similar tool prefix unless explicitly requested.
   - Check for open PRs for that branch with `gh pr list --head <branch> --state open --json number,url,baseRefName,headRepository,headRepositoryOwner,isDraft,title` (for forks, filter the JSON by `headRepositoryOwner`/`headRepository`—`gh pr list --head` does not support `<owner>:<branch>`).
   - **1 open PR found:** update it.
   - **0 open PRs found** (including when only merged or closed PRs exist for the branch name): create a new **draft** PR (`gh pr create --draft`).
   - **Multiple open PRs found:** pick the one matching the requested base branch, or ask the user which PR to update if still ambiguous.
3. **When updating an existing PR:** Read its current metadata and body first (`gh pr view <number> --json number,url,title,body,isDraft,baseRefName`) and review the full branch diff against its base branch.
   - **Preserve manual edits and existing media:** Treat the existing PR body as a living document—do not regenerate it from scratch. Keep manually added details, notes, custom sections, links, screenshots, and videos intact instead of stripping them to fit the template. Only modify or remove existing content when it is factually contradicted/obsoleted by the new changes or the user explicitly asks to replace or prune it (and flag any substantial removal, or ask first if unsure).
   - Do not change draft/ready state unless requested.

## Before drafting the body

- Always open new pull requests as a **draft**.
- Ask the user every time (both when creating and when updating a PR) whether they want to record, add, or update demo video(s), unless they already answered in the current request.
- If the user opts in to recording, adding, or updating demo video(s), follow [the demo video skill](../demo-video/SKILL.md) (and any repo-local demo recording skill or UI capture guide) before recording or attaching videos—for user-supplied clips, skip capture rules unless asked to re-record.
- Omit any optional section that does not apply (never write "None" or "N/A").

## Structure

Use sections in this order:

1. **Opening pair** — pick the pair that fits the PR:
   - Bug fixes, regressions, or UX/perf issues: `## Problem` (1–3 short sentences describing what is broken or painful) followed by `## Solution`.
   - Features, refactors, infra, chores, or docs: `## Why` (1–3 short sentences explaining the intent first as a short story) followed by `## Changes`.
   - Under `## Solution` / `## Changes`, write 1–6 concise bullets covering the major changes.
2. **`## Also`** *(optional)* — at most 5 short bullets for secondary or cross-cutting work, summarized at a high level (no file/spec name lists or micro-optimization inventories).
3. **`## Deploy notes`** *(optional)* — include only for DB schema migrations, wire-protocol or config/env changes, breaking changes, or required deploy/rollback steps.
4. **`## Demo`** *(or **`## Demos`** for multiple videos; optional — above screenshots)* — include when the PR has demo video(s) (intended for visual or interactive UI changes). Follow [the demo video skill](../demo-video/SKILL.md) for recording, encoding, and validation. When including more than 1 video, give each its own short `### <Label>` subheading (such as `### Before` / `### After` or `### <Flow>`). Directly above each embedded video, write 1–2 short sentences stating the initial state and outcome shown (and explain why if a `Before` clip could not be faithfully reproduced). When updating a PR, keep existing videos unless the user asks to replace or remove them.
5. **`## Screenshots`** *(optional — for UI changes)* and/or **`## Example output`** *(optional — for CLI/API changes)*.

## Brevity and writing style

- Keep each bullet to 1–2 lines (about 25 words max). Describe user-facing capabilities or architectural outcomes—not exhaustive lists of buttons, ratios, durations, character limits, CSS tweaks, or schema versions (put migration details in `## Deploy notes`). Avoid nested parentheticals.
- Do not mention validation or test-run results. Instead, when tests were added, state how many and what kind (no test list or details) as the final bullet of `## Also` (or of `## Solution` / `## Changes` when `## Also` is omitted).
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
- For CLI or API changes, show concise example commands and output under `## Example output`.

## Attaching media and editing the body

- Upload screenshots and demo videos with `gh pr create --draft --body-file <file> --attach ...` or `gh pr edit <number> --body-file <file> --attach ...`: reference local paths in `--body-file` (such as `![alt](./after.png)` for images and `![](./demo.mp4)` for videos) and pass each path via `--attach` so `gh` uploads them to GitHub `user-attachments` and rewrites the links inline. Prefer `gh` over host PR tools when uploading local media attachments or rewriting `--body-file` links.
- When updating an existing PR with `--body-file`, keep existing `user-attachments` image/video URLs verbatim for any media you are retaining so `gh pr edit` does not drop them.
- Do not pass `#alt` text for videos (videos render as players without alt text).
- Before uploading screenshots or videos, verify they contain no secrets, credentials, private notifications, or sensitive data.
- Never commit PR screenshots or demo videos to git.
- Write `--body-file` as UTF-8 without a BOM and verify the rendered GitHub Markdown formatting (tables, line breaks, and rewritten attachment URLs) with `gh pr view` after creating or editing.

## Report

- Reply concisely with a clickable Markdown link to the PR (`[PR #<n>](<url>)`) and its state — e.g., `Opened draft [PR #99](<url>)` for a new PR (new PRs always open as drafts), or `Updated [PR #99](<url>) (draft)` / `Updated [PR #99](<url>) (ready for review)` for an update — plus any notable body or media changes.
