---
name: finish-pr
description: Prepare an existing pull request for merge by archiving and syncing OpenSpec changes when applicable, cleaning commits, ensuring CI is green, and marking the PR ready (without merging). Use when asked to make a PR ready, prepare a PR for merge, or finish a PR (implicitly or explicitly). Do not use for creating/updating PRs, standalone OpenSpec archive/sync requests, or CI-only watching/babysitting.
---

# Finish PR

Take an **existing** open pull request to merge-ready state.

## Boundaries

- **Never create a new PR** (if no open PR exists, inform the user and stop) and **never merge** unless explicitly asked.
- Only full finish/ready/merge-prep requests authorize OpenSpec archiving, history cleanup, and marking ready. Do not perform those on standalone archive/sync requests or CI-only watching/babysitting requests; use `create-or-update-pr` for drafting or updating PR descriptions/media.

## 1. Resolve the open PR and inspect state

1. **Resolve target PR:** Use calling context or an explicitly named PR number/URL first. Otherwise run `git branch --show-current` and `gh pr list --head <branch> --state open --json number,url,baseRefName,headRepository,headRepositoryOwner,isDraft,title` (for forks, match `headRepositoryOwner`/`headRepository` in the JSON—`gh pr list --head` does not support `<owner>:<branch>`).
   - **0 open PRs** (even if closed/merged PRs exist): inform the user that nothing was found and stop.
   - **Multiple open PRs:** match the requested base branch or head repo, or ask if still ambiguous.
2. **Validate PR and checkout:** Read `gh pr view <number> --json number,url,title,body,state,isDraft,baseRefName,headRefName,headRefOid,headRepository,headRepositoryOwner,mergeable,mergeStateStatus`.
   - Stop unless `state == OPEN`.
   - Fetch fresh remote refs and verify the local checkout matches the PR's head repository and `headRefName`. If on another branch or remote has unexpected commits ahead of local `HEAD`, stop and inspect/ask before touching history.
   - If `mergeable == CONFLICTING`, flag the conflict early (GitHub suppresses normal `pull_request` CI during conflicts) and resolve or ask before waiting on CI.
   - Inspect `git status` and `merge-base(<baseRefName>, HEAD)..HEAD`. Do not commit yet: note PR-related local edits to fold in Step 3, and leave unrelated or WIP local edits untouched (pause and ask if ambiguous).

## 2. Archive and sync OpenSpec (when applicable)

- Skip completely if the repo has no `openspec/changes/` directory.
- Find any unarchived change under `openspec/changes/` (excluding `archive/`) belonging to this PR's diff. Ignore unrelated open changes; pause and ask only if ownership is ambiguous. Continue if no matching unarchived change exists.
- Read [OpenSpec conventions](../_references/openspec.md) (invoking `finish-pr` authorizes archiving and syncing the PR's change). Confirm the change is **tasks-complete** and the actual implementation passes local verification (run relevant checks if unverified; remote green CI only substitutes when `HEAD` is clean and unchanged). Pause and ask if tasks are incomplete or checks fail; otherwise archive and sync per OpenSpec conventions.

## 3. Clean commits and push

Read [Commit message conventions](../_references/commit-messages.md) and review `merge-base(<baseRefName>, HEAD)..HEAD` plus any PR-related uncommitted or OpenSpec archive edits.

- **Commit grouping:**
  - Prefer combining feature implementation and its archived+synced OpenSpec updates into **1 commit**—especially whenever commit history is squashed or rewritten. Keeping them as 2 commits is allowed **only** in order: `1. code` → `2. archived+synced spec change`.
  - Keep unrelated PR commits (e.g., CI fixes, deploy scripts, AI skill updates, or unrelated test/perf/bug fixes) in separate commits—never squash them into the feature commit, and do not pull in unrelated local working-tree edits.
  - Format every commit in the PR range per [Commit message conventions](../_references/commit-messages.md).
- **Guardrails & push:**
  - Never rewrite commits reachable from `<baseRefName>`, and pause and ask before rewriting commits authored by another contributor.
  - Push with `git push --force-with-lease` if history was rewritten (regular `git push` if only appending).

## 4. Ensure CI is green

- Skip waiting if nothing was pushed and all applicable checks on `HEAD` already passed.
- Otherwise prefer the host environment's PR/CI watch and log tools when available (no `sleep` loops; unwatch before handing back); fall back to `gh pr checks <number> --watch` and `gh run view <run-id> --log-failed` in plain CLI environments.
- Keep a draft PR as draft while CI runs unless the repo's CI explicitly skips draft PRs (in which case refresh any stale PR body first, then mark ready so checks trigger).
- Confirm checks actually ran on the final pushed `HEAD`—do not treat an empty check list right after pushing as green (unless the repo has no CI), and do not count cancelled or missing expected checks as passing.
- **On failure:** Diagnose the root cause from logs and fix it cleanly (no weakened assertions or blind retries). If a fix changes specified behavior, reopen and update the spec per [OpenSpec conventions](../_references/openspec.md). Place the fix per Step 3's grouping rules, push, and re-watch; escalate on external/infra blockers or unresolved failures.

## 5. Refresh stale body, mark ready, and report

- If late commits or CI fixes made the PR body inaccurate, re-read the current body and update it with `gh pr edit --body-file` (UTF-8 without BOM), preserving all manual edits, custom sections, and existing `user-attachments` media URLs verbatim (do not re-ask about demo videos unless visual behavior changed).
- Run `gh pr ready <number>` if still a draft (and follow any checks newly triggered by marking ready).
- Report concisely:
  - Clickable PR link (`[PR #<n>](<url>)`) and ready status (plus any known merge blockers if present)
  - Final commit list (`<short-sha> <subject>`)
  - OpenSpec status (`archived & synced`, `already archived`, or `not applicable`)
  - CI checks summary
