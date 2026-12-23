---
name: finish-pr
description: Prepare an existing pull request for merge by archiving and syncing OpenSpec changes when applicable, cleaning commits, ensuring CI is green, and marking the PR ready (without merging). Use when asked to make a PR ready, prepare a PR for merge, or finish a PR. Do not use for creating/updating PRs, standalone OpenSpec archive/sync, or CI-only watching/babysitting.
---

# Finish PR

- **Never create a new PR** (if no open PR exists, inform the user and stop) and **never merge** unless explicitly asked.
- Only full finish/ready/merge-prep requests authorize OpenSpec archiving, history cleanup, and marking ready. Standalone archive/sync and CI-only requests belong outside `finish-pr`; use `create-or-update-pr` for drafting or updating PRs.

## 1. Resolve the open PR and inspect state

1. **Resolve target PR:** Use calling context or a named PR number/URL first. Otherwise run `git branch --show-current` and `gh pr list --head <branch> --state open --json number,url,baseRefName,headRepository,headRepositoryOwner` (for forks, filter by `headRepositoryOwner`/`headRepository`—`--head` does not support `<owner>:<branch>`).
   - **0 open PRs** (even if closed/merged PRs exist): stop and tell the user.
   - **Multiple open PRs:** match base branch or head repo, or ask if ambiguous.
2. **Validate PR and checkout:** Run `gh pr view <number> --json number,url,body,state,isDraft,baseRefName,headRefName,headRefOid,headRepository,headRepositoryOwner,mergeable,mergeStateStatus`.
   - Stop unless `state == OPEN`.
   - Fetch remote refs and verify local checkout matches the PR's head repo and `headRefName`. Stop and inspect/ask if on another branch or if remote has unexpected commits ahead of `HEAD`.
   - Inspect `git status` and `merge-base(origin/<baseRefName>, HEAD)..HEAD`. Do not commit yet; note PR-related local edits for Step 3 and leave unrelated/WIP edits untouched (ask if ambiguous).
   - **Rebase onto `origin/<baseRefName>` only when** explicitly requested, `mergeable == CONFLICTING`, or `mergeStateStatus == BEHIND` blocks merge—never unconditionally. Pause and ask first if another contributor authored PR commits, if local edits block a clean rebase, or if conflicts are non-trivial.

## 2. Archive and sync OpenSpec (when applicable)

- Skip to Step 3 if there is no `openspec/changes/` directory or no unarchived change (excluding `archive/`) belongs to this PR; ignore unrelated changes and ask only if ownership is ambiguous.
- Read [OpenSpec conventions](../_references/openspec.md) (the finish request authorizes archive/sync).
- Confirm **tasks-complete** and passing verification (run local checks if unverified; green remote CI substitutes only if the working tree is clean and matches `headRefOid`). Pause if incomplete or failing; else archive and sync.

## 3. Ensure commits are clean

- Review `merge-base(origin/<baseRefName>, HEAD)..HEAD` and any PR-related uncommitted or archive edits against [Commit message conventions](../_references/commit-messages.md) and the grouping rules below.
- **Skip rewriting** if every PR commit already complies and there are no PR-related edits to commit—do not rewrite to nitpick wording or combine an already-valid `code` → `archive+sync` pair.
- **When committing new archive/sync edits or rewriting history:** prefer 1 combined implementation + archive/sync commit; if separate, `code` must come before `archive+sync`.
- Keep unrelated PR commits (CI, deploy scripts, AI skills, unrelated fixes) separate—never squash them into the feature commit, and never stage unrelated local edits.
- Never rewrite commits reachable from `origin/<baseRefName>`, and pause and ask before rewriting commits by another contributor.
- Push **only if `HEAD` differs from `headRefOid`**: use a regular `git push` for fast-forwards, or `git push --force-with-lease` for intentional non-fast-forward rewrites.

## 4. Ensure CI is green

- Skip waiting if all expected checks already passed on the final `HEAD` SHA.
- Otherwise prefer host PR/CI watch and log tools when available (no `sleep` loops; unwatch before handing back), falling back to `gh pr checks <number> --watch` and `gh run view <run-id> --log-failed`.
- Keep drafts as draft while CI runs unless CI explicitly skips drafts (if so, refresh any stale body per Step 5 first, then mark ready).
- Confirm checks ran on the final `HEAD`—never treat an empty list right after pushing as green (unless the repo has no CI), nor cancelled or missing expected checks.
- **On failure:** Diagnose from logs and fix the root cause (no weakened assertions or blind retries); escalate on external blockers or unresolved failures.
  - If the fix changes specified behavior, reopen and update the change per [OpenSpec conventions](../_references/openspec.md), pause for user approval at OpenSpec's review boundary, then apply and repeat Steps 2–4; otherwise place the fix per Step 3, push, and re-watch.

## 5. Refresh stale body, mark ready, and report

- If late commits or CI fixes made the PR body stale, re-read it and run `gh pr edit <number> --body-file` (UTF-8, no BOM), preserving manual edits, custom sections, and `user-attachments` URLs verbatim (skip demo-video prompts unless visual behavior changed).
- Run `gh pr ready <number>` if still a draft (and follow any checks newly triggered by marking ready), then re-query `gh pr view <number> --json state,isDraft,mergeable,mergeStateStatus`. If marking ready unmasks `BEHIND` or `CONFLICTING`, rebase per Step 1 and repeat Steps 3–5.
- Report concisely: clickable `[PR #<n>](<url>)` + ready status (and any fresh merge blockers from `mergeStateStatus`), final commits (`<short-sha> <subject>`), OpenSpec status (`archived & synced` / `already archived` / `not applicable`), and CI summary.
