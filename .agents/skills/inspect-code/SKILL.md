---
name: inspect-code
description: Review bugs, security, spec compliance, architecture, unnecessary changes, and performance. Attribute each finding to the reviewed change or its baseline. Defaults to local edits in the primary checkout and the whole change in a linked worktree. Accepts explicit targets and path restrictions. Use when explicitly invoked.
---

# Inspect code

Review selected code changes and relevant surrounding code against user intent, existing specs, and related spec changes. Allocate effort by path risk and impact; ignore non-code files except relevant specs and change artifacts.

## Resolve scope

Before investigating, resolve and state the repository, base and target commit IDs or working-tree snapshot, comparison semantics, and path restrictions. Pin revision references to commit IDs. Ask for clarification only when the requested target is genuinely ambiguous. Report unavailable refs or history instead of silently substituting another target.

| Requested target | Default comparison |
| --- | --- |
| Primary checkout default (on any branch) | Uncommitted changes against HEAD, or the empty tree before the first commit. |
| Linked worktree default (including detached HEAD) | Combined effect of the commits from `merge-base(parent, HEAD)` to HEAD plus this worktree’s uncommitted changes. |
| Explicitly uncommitted only | Uncommitted changes in the selected checkout, even in a linked worktree. |
| Commit `C` | Its parent to `C`; use the first parent for a merge and state that choice. |
| Range `A..B` | Combined endpoint diff from `A` to `B`. |
| Last `N` commits on branch `B` | Combined diff from `B~N` to `B`, counting first-parent commits and stating that convention. |
| Branch `B` compared with base `A` | Common ancestor `merge-base(A, B)` to `B`, unless the user specifies different comparison semantics. |

- **Precedence & paths:** Use the checkout default when the user omits a target or refers generally to their checkout. An explicit revision, range, base, or uncommitted-only request takes precedence; a path alone narrows the default scope. Apply path restrictions to findings, reading outside them only for context.
- **Linked worktrees:** Detect via `git rev-parse --path-format=absolute --git-dir --git-common-dir` (the canonical paths differ). Resolve the parent from the stated base or reliable local evidence (e.g., a branch-creation reflog naming the source branch); a same-branch remote tracking ref is only the publication target, and the primary checkout's current branch alone does not establish parentage. Ask if the base cannot be established or plausible parents give different merge bases.
- **Local edits:** Capture staged, unstaged, and non-ignored untracked code and relevant specs; compare base against both index and working copy (including untracked files) and report material differences between them. Use `HEAD` to distinguish committed work from local edits; omit committed issues already fixed in both captured states.
- **Revisions & history:** Explicit revision targets exclude local edits unless requested. Use the empty tree as base for a root commit or a last-`N` selection including it. Review commits individually only when requested, using each commit's own code and specs.
- **Read-only inspection:** Read surrounding code, dependencies, and relevant specs from the target revision (or matching captured index/worktree), using base for prior behavior, and anchor file and line references there. Inspect other branches via Git object reads or a temporary export without switching checkouts or modifying the working tree or index.

## Review

Establish a shared brief: resolved scope and path restrictions, base and target identities, snapshot identity, changed areas, intent, constraints, and spec references. Identify the applicable requirements from user-provided specs, related change artifacts, and specs at the target revision; record unresolved conflicts or missing sources in the shared brief. Track coverage of changed areas and affected requirements. Give every reviewer the same unchanged code and spec state, with access to surrounding code and dependencies as needed. Isolate a snapshot if concurrent edits are likely; otherwise verify reviewed files stayed unchanged. Disclose invalidated coverage rather than combining different states.

For substantial changes involving interacting areas or requirements, or significant state or scaling risk, coordinate four independent specialists. For small, localized changes, perform the same four focused passes within one agent.

- **Bugs and security:** Start from the changed code and trace its execution paths, edge cases, state transitions, and failure handling. Check those paths and their trust boundaries for security flaws, including unsafe handling of untrusted input, missing authorization, injection, unsafe file access, secret exposure, and resource exhaustion, where relevant. Include introduced bugs and security issues and pre-existing ones directly related to that changed code, even on unchanged lines. Follow surrounding code and dependencies only to assess those paths. Do not search unrelated code for issues; honor explicit path restrictions.
- **Spec compliance:** Check each affected requirement and omitted scenario against implementation. Distinguish implementation deviations from spec omissions; absence from a spec alone does not prove a defect.
- **Architecture:** Examine responsibilities, ownership, dependency boundaries, reuse, duplication, unnecessary changes, leftover or orphaned code, and avoidable complexity, consulting [architecture smells](references/architecture-smells.md) in both single-agent and specialist passes. Look for simpler ways to meet the same intent without regressing other qualities or adding technical debt: test suspect changes by asking what fails if omitted to justify removal, check for dead code made obsolete by the change, and prefer standard library/platform APIs supported by the project's target (or existing repo utilities) over custom solutions or avoidable third-party dependencies when they preserve correctness, clarity, and performance. Favor low-hanging fruit and the smallest complete correction to underlying problems, while still flagging significant architectural issues even when fixes are larger.
- **Performance:** Consult [performance review](references/performance-review.md) in both single-agent and specialist passes to trace affected operations, investigate plausible base-vs-target costs, and return performance coverage even with no findings.

Give each specialist the shared brief (including read-only rules and return format) and their assigned concern; give the Architecture and Performance specialists their references. Keep reviews independent until all initial results are collected. Each returns findings with base and target evidence, impact and triggering scenarios, areas and requirements checked, and coverage gaps; finding nothing is acceptable. Review read-only: do not edit source, specs, or the index. Isolate checks that would modify reviewed files.

Forbid recursive delegation. Schedule direct reviewers within available concurrency, using waves if needed, and wait for every required result. If delegation is unavailable or a reviewer fails, complete the pass locally where possible; disclose remaining gaps. Allow one review round and at most one focused clarification round to resolve evidence or recommendation conflicts. Disclose unresolved uncertainty; do not loop until no findings remain.

## Reconcile

After collecting all passes, ask of every finding: would the same issue have occurred under the same conditions before the inspected changes? Compare base and target under the requirements in force at each endpoint.

- **Introduced:** Identify the inspected change that caused the issue, made it reachable for the first time in this scenario, or materially worsened its impact. If older code is involved, state what the change caused.
- **Pre-existing:** Show that the issue already occurred or was reachable at the base without the inspected change and that the change did not materially worsen it. Explain its direct connection to the changed behavior. Discovering an old issue during review has no bearing on its origin.

Compare performance on equivalent inputs via measurements or code evidence (e.g., rebuilds per edit), reporting a material increase once as introduced with prior cost in **How**. Distinguish new vs. existing unmet requirements for spec violations, and name the actor/input and trust boundary for security findings. A changed line or a target-only measurement cannot by itself establish origin.

Merge duplicate causes, resolve conflicting recommendations using evidence and measured tradeoffs, and check cross-cutting interactions and coverage gaps. Retain supported findings reported by only one reviewer; agreement is not proof. Report only after every required result is accounted for and reconciliation is complete.

## Report

Follow this layout for every review (including clean reviews; say so if no actionable findings exist). Review only unless the user also requests fixes:

```markdown
- **Reviewed scope:** <repo; comparison semantics; path restrictions; pinned IDs (`base → target`, or `HEAD`/empty tree for local-only; note merge-base/empty tree; include parent ref, merge-base ID, and worktree `HEAD` for linked worktrees); **Uncommitted changes** snapshot (staged/unstaged/untracked) or clean>
- **Related specs and spec changes:** <existing specs/sections by path or link; related changed specs/proposals separately with change IDs/paths and summary; or none/unavailable>

## Introduced issues
<!-- "None confirmed." if empty. Otherwise show nonempty subgroups in order:
     ### Architectural | ### Performance | ### Bugs | ### Security issues | ### Spec violations -->
1. [Introduced] <Category> · <Main product code | Test code | Scripts> · <Title>
- **Current:** <current behavior, file/line refs or measurements, uncertainty/limits, index vs. working-copy state if different>
- **How:** <reviewed edit(s) by file/line or symbol, base behavior, how the change caused/exposed/worsened it, responsible commit or local state>
- **Impact:** <user consequence, prerequisites, UI steps (distinguish reproduced vs. code-inferred); if no UI/direct user impact, say so and give supported non-UI or maintenance impact without inventing steps>
- **Expected:** <behavior or design outcome that should hold>
- **Why:** <spec section, user requirement, contract, or established behavior; label design judgments/inferences with their basis>
- **Fix:** <concrete change, expected benefit, and tradeoffs>
- **Spec change:** `none`, or spec section to add/amend with summary and needed clarification

## Pre-existing issues
<!-- Same subgroup order; use `[Pre-existing]`, omit **How**, include available baseline evidence in **Current**. -->

## Coverage
<!-- Review mode, checks, remaining gaps. List supported findings with unresolved origin once here (continuing numbering, `[Origin unconfirmed]`, omit **How**, state missing baseline evidence in **Current**). -->
**Performance coverage:** <inspected paths/workloads, measurements/results or why none ran, unresolved gaps; distinguish no confirmed finding from incomplete coverage or unmeasured impact—never imply completeness>
```

- **Title category (first applicable):** `Bug` (concrete incorrect behavior in a supported scenario, or evidenced security weakness) → `Spec violation` (explicit requirement missing/violated; cite it, not an inferred preference) → `Performance` (supported execution-cost, resource-use, or scaling problem—even with an architectural fix) → `Architectural` (supported design, maintainability, or simplification improvement).
- **Dedupe, placement & ordering:** Report each problem once (cite violated requirements in **Why** and put structural remedies in **Fix**; never duplicate for an architectural cause). Place security weaknesses under **Security issues** with category `Bug`. Name the concrete cost in performance titles (e.g., `1. [Introduced] Performance · Main product code · Dragging one part rebuilds every preview`). Number continuously across the whole report; within each subgroup order by where the fix belongs (`Main product code`, `Test code`, `Scripts`), ranked by impact within each.

Skill maintenance only: consult [workflow evaluation](references/workflow-evaluation.md) when assessing changes to this skill.
