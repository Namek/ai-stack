---
name: create-or-update-pr
description: Create a draft pull request or update an existing one for the current branch using concise structured descriptions, screenshots, optional demo videos, and gh media attachments. Use whenever creating, drafting, or updating a pull request (including after force-pushing or rewriting commits on an open PR), implicitly or explicitly.
---

# Create or update PR

Create a draft pull request or update the existing pull request for the current branch.

- When creating commits as part of preparing or updating a PR, follow [Commit message conventions](../_references/commit-messages.md).
- For finishing an existing PR (archiving/syncing OpenSpec, cleaning commit history, babysitting CI, and marking ready for merge), use `finish-pr` instead.

## 1. Decide whether to create or update

1. **Use calling context first:** If the conversation already identifies the target PR (or the user names a PR number/URL), update that PR. If the user explicitly asks to open a new PR (for example, against a different base branch), follow that intent unless an open PR already exists for the same head and base.
2. **Check the current branch in a fresh context:** Resolve the branch with `git branch --show-current`.
   - If you need to create a branch first, give it a short descriptive name and never apply a `codex/` or similar tool prefix unless explicitly requested.
   - Check for open PRs for that branch with `gh pr list --head <branch> --state open --json number,url,baseRefName,headRepository,headRepositoryOwner,isDraft,title` (for forks, filter the JSON by `headRepositoryOwner`/`headRepository`—`gh pr list --head` does not support `<owner>:<branch>`).
   - **1 open PR found:** update it.
   - **0 open PRs found** (including when only merged or closed PRs exist for the branch name): create a new **draft** PR (`gh pr create --draft`)—**except** during an automatic post-rewrite audit (after force-pushing or rewriting commits), where you must exit without opening an unsolicited draft PR.
   - **Multiple open PRs found:** pick the one matching the requested base branch, or ask the user which PR to update if still ambiguous.
   - During `finish-pr`, Step 5's mandatory audit already covers post-rewrite checks (do not invoke `create-or-update-pr` separately).
3. **When updating an existing PR:** Freshly read its live metadata, title, and body (`gh pr view <number> --json number,url,title,body,isDraft,baseRefName,headRefOid`—never from conversation memory), fetch `origin/<baseRefName>` if needed, push PR commits or reconcile so `HEAD` matches `headRefOid`, and review the final net diff `merge-base(origin/<baseRefName>, HEAD)..HEAD`.

## 2. Load shared PR description conventions

1. **Read and apply [PR description conventions](../_references/pr-description.md)** in full before drafting, auditing, or editing the PR (required in every fresh or compacted session).

## 3. Draft state and demo videos

- Always open new pull requests as a **draft**.
- Ask the user whether they want to record, add, or update demo video(s) on explicit PR creation/update requests and initial draft creation (unless already answered in the current request). Skip this generic prompt during automatic post-rewrite audits and routine same-draft refreshes when no visual behavior changed and no existing video is stale.
- If the user opts in to recording, adding, or updating demo video(s), follow [the demo video skill](../demo-video/SKILL.md) (and any repo-local demo recording skill or UI capture guide) before recording or attaching videos—for user-supplied clips, skip capture rules unless asked to re-record.

## 4. Create or update and report

- Apply [PR description conventions](../_references/pr-description.md) to create the draft PR (`gh pr create --draft`) or perform conditional, field-specific `gh pr edit` updates (preserving manual edits, verifying retained media, and keeping draft/ready state unchanged on updates unless requested).
- Reply concisely with a clickable Markdown link to the PR (`[PR #<n>](<url>)`) and its state — e.g., `Opened draft [PR #99](<url>)` for a new PR (new PRs always open as drafts), or `Updated [PR #99](<url>) (draft)` / `Updated [PR #99](<url>) (ready for review)` for an update — plus any notable body or media changes (including any stale media re-captured, replaced, or removed).
