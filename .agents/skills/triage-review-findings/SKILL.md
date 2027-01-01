---
name: triage-review-findings
description: Triage and prioritize code review findings (such as inspect-code output) into full, partial, or rejected actions based on real-world impact, risk/churn, and origin. Use after a code review to focus on problems worth fixing now and decide fix order.
---

# Triage review findings

Filter, triage, and prioritize findings from the current review (or the review output the user points to) so work stays focused on solving real problems in the right order. Stay read-only: do not edit code or start handoffs unless explicitly asked. Respect any extra scope or filtering criteria the user adds when invoking this skill. If no findings are available in context, ask which review to triage.

## Criteria

Balance two goals: **don't merge new regressions or avoidable tech debt into the codebase**, and **don't derail the change fixing unrelated legacy debt or churning settled design decisions**.

Origin sets the bar:

- **Introduced (`🆕`) — protect the codebase from getting worse:** Fix concrete defects, regressions, and **low-risk, contained maintainability debt** introduced by the change (non-trivial duplication including in test harnesses, redundant logic, explicit repo-standard violations like `AGENTS.md`). Still reject **non-improvements**—subjective taste nits with no repo rule or real harm, speculative abstractions (e.g., splitting files purely for size), defensive hardening for unrealistic inputs, and unmeasured cold-path/one-shot optimizations—even when trivial.
- **Pre-existing (`🏛️`) — defer legacy debt by default:** The codebase already lives with it; reject routine cleanup, style, or minor issues. Fix pre-existing findings only when they are **major** (real bug, security risk, meaningful performance/spec problem, or a significant structural/invariant flaw) **and** sit in code this change heavily touches or directly exposes.

Map each finding to an action:

- **✅ Do fully** when the finding is:
  - An **introduced** bug, meaningful hot-path/repeated-interaction/scaling performance regression, or architecture problem that actively causes/enables bugs, broken invariants, or avoidable complexity.
  - An **introduced** concrete maintainability/hygiene issue (non-trivial duplication in product or test code, redundant branches, explicit repo-standard violations) with a low-risk, contained fix (local to the change or a mechanical shared-helper extraction with the copied-from file) that preserves behavior, contracts, and settled design/spec decisions.
  - An **introduced** security issue, spec violation, or spec omission that merits action under the impact rules below.
  - A **major pre-existing** bug, security issue, meaningful performance issue, spec contradiction/omission, or significant structural/invariant flaw directly exposed by or sitting in code heavily touched by the reviewed change.
- **🟡 Do partially** when any finding—including a **Bug**, **Performance**, or **Architectural** finding—mixes a concrete fix worth taking now (introduced defect/hygiene fix, major touched pre-existing fix, or prerequisite for another finding) with speculative cleanup, unrelated legacy refactoring, over-broad restructuring, or **reversing a settled design/spec decision** for modest incremental benefit. State exact **Keep** and **Drop** boundaries.
- **❌ Reject for now** when a finding is a non-improvement (subjective nit without a repo rule or real harm, speculative "cleaner/safer future architecture", unmeasured cold-path/modal-action optimization, defensive hardening for unrealistic inputs), a high-churn refactor or settled design/spec reversal without proportionate benefit, a non-major or loosely related **pre-existing** issue/cleanup better deferred, already resolved in newer edits, or unsupported by its claimed impact.

Apply the same pragmatic bar to security, specs, tests, and design tradeoffs—do not treat category labels or "no user-facing impact" as automatic triggers:

- **Security issues:** Never auto-prioritize a finding just because it is labeled security. Triage it like any other finding: weigh its real-world impact and how easily and realistically it can be triggered in practice.
- **Spec violations and omissions:** Treat severity as a spectrum based on concrete conflict, contract coverage, and impact:
  - Prioritize **higher** when the implementation contradicts an explicit spec, specs contradict each other, or the change introduces meaningful user-visible behavior, invariants, or persisted contracts omitted from the spec.
  - Prioritize **lower** when a spec is merely ambiguous, has minor wording drift, or omits an incidental/implementation detail with little practical harm.
  - State clearly whether the fix belongs in **code**, **spec**, or **both** (do not change working code just to satisfy an outdated or overly narrow spec).
- **Settled design & spec decisions:** Treat overturning an intentional prior design or spec decision (e.g., ADR, established contract, or deliberate `design.md` tradeoff) as high churn—only reverse it for a concrete bug, broken invariant, security risk, or severe ongoing cost that cannot be resolved cleanly within it (otherwise use `🟡` for the minimal in-design fix).
- **Tests & active artifacts are not churn:** Never reject or downgrade a worthwhile fix or cleanup because tests or in-flight change artifacts (e.g., `tasks.md`, incidental design notes) must be updated; treat test impact as a constraint only when a test guards a real regression or contract the change would break.

## Prioritization

Assign `🔴 P1`, `🟠 P2`, or `🔵 P3` to every actionable finding (`✅` or `🟡`), and `—` to rejected findings (`❌`). Rank all actionable findings together by the impact of the **kept** scope—do not automatically rank `✅` above `🟡` (e.g., a `🟡` bug or performance fix can outrank `✅` hygiene cleanup):

- **🔴 `P1` (High):** Primary-path bugs or broken invariants, realistic high-impact security flaws, major performance regressions, or breaking spec/contract conflicts.
- **🟠 `P2` (Medium):** Edge-case bugs, lower-impact security issues worth fixing, moderate performance/architectural issues, or meaningful non-breaking spec omissions.
- **🔵 `P3` (Low):** Contained `🆕` maintainability/hygiene debt and minor spec clarifications worth taking now.

Within a tier, keep `#` order unless a prerequisite should be fixed first (note the dependency).

## Verification

Evaluate each finding from its review evidence, not just its title. Trust concrete review evidence for clear-cut bugs and regressions; spot-check cited code only when a decision is borderline, a claim looks overstated or contradictory, or you need exact **Keep**/**Drop** boundaries for a `🟡` split.

When spot-checking code, inspect the **exact revision or snapshot** cited by the review (for example, via `git show <rev>:<path>` if the working tree is dirty or on another commit). If a finding is already fixed in newer working-tree edits, mark it `❌` and note that it is already resolved in the current tree rather than claiming the review was wrong. Preserve the review's origin attribution; if inspecting the reviewed revision disproves it, note the correction explicitly.

## Output format

Include **every** finding from the review in its original `#` order without renumbering, re-sorting table rows, or silently dropping rows, so IDs stay aligned with `inspect-code` and `handoff-review-findings`. If the input findings are unnumbered, number them sequentially; if origin is not provided and cannot be confirmed, use `❓`. Include `❓` (`Origin unconfirmed`) in the legend and summary only when such findings exist; triage unconfirmed-origin findings by concrete impact and note what baseline evidence is missing. Append `🔍` in the `Origin` cell (e.g., `🆕 🔍`) for any finding you directly re-audited against code, and include `· 🔍 Re-audited in code` in the legend only when present (keep `🔍` out of **Summary**). Keep **Summary** to numbers and emojis only (do not repeat the legend labels), and double-check that both the action counts and origin counts sum to the exact number of table rows.

Start the response with this structure:

**Legend:**
- **Action:** ✅ Do fully · 🟡 Do partially · ❌ Reject for now
- **Origin:** 🆕 Introduced by this change · 🏛️ Pre-existing *(add `· ❓ Origin unconfirmed` and/or `· 🔍 Re-audited in code` if present)*
- **Priority:** 🔴 P1 High · 🟠 P2 Medium · 🔵 P3 Low *(actionable only; `—` for ❌)*

**Summary:** **X** ✅ · **Y** 🟡 · **Z** ❌ (**A** 🆕, **B** 🏛️)

| # | Issue | Origin | Action | Priority | Rationale / Scope |
| ---: | --- | :---: | :---: | :---: | --- |
| 1 | Short title from the review | 🆕 🔍 | 🟡 | 🔴 P1 | **Keep:** minimal in-design fix needed now (reference related findings like `#8`). **Drop:** broader redesign, settled spec reversal, or unrelated cleanup. |
| 2 | Short title from the review | 🏛️ | ✅ | 🟠 P2 | Concrete user-facing bug or measurable cost directly exposed by this change. |
| 3 | Short title from the review | 🆕 | ❌ | — | Evidence-based reason the finding is a non-improvement, speculative refactor, or not worth the churn. |

- In **Rationale / Scope**, do not repeat details already stated in the review—include only what explains the decision (the deciding factor, **Keep**/**Drop** boundaries, cross-finding dependencies, or newly verified code facts).
- For every **🟡 Partial** row, always state explicit `**Keep:** ... **Drop:** ...` boundaries.
- For every **❌ Reject** row, account for every concrete user-facing symptom claimed in the finding—briefly explain why each does not hold up, is merely cosmetic/minor, or is not worth fixing now (a minor symptom does not by itself justify `✅`).
- Mention cross-finding dependencies when fixing one finding solves or unblocks others.
- Link cited files only when needed to support a **Keep**/**Drop** boundary or a re-audit pushback (avoid repeating file links already listed in the review).
- End with **By action:** and **By priority:** ID lists (tag `🟡` items with `*(partial)*` and use `none` for empty buckets):

  **By action:**
  - ✅ #2
  - 🟡 #1
  - ❌ #3

  **By priority:**
  - 🔴 **P1:** #1 *(partial)*
  - 🟠 **P2:** #2
  - 🔵 **P3:** none
  - **Rejected:** #3
