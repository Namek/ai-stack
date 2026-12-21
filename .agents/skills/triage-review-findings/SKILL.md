---
name: triage-review-findings
description: Triage code review findings (such as inspect-code output) into full, partial, or rejected actions based on real-world impact and origin. Use after a code review to focus on problems worth fixing now.
---

# Triage review findings

Filter and triage findings from the current review (or the review output the user points to) so work stays focused on solving real problems. Stay read-only: do not edit code or start handoffs unless explicitly asked. Respect any extra scope or filtering criteria the user adds when invoking this skill. If no findings are available in context, ask which review to triage.

## Criteria

Optimize for solving concrete problems, not speculative improvements with no demonstrated benefit (such as restructuring for vague future safety, splitting files purely for size, or refactoring without fixing an active defect, invariant failure, or measurable cost). **Fix size is not a reason to keep a finding**—reject minor cosmetic nits, defensive hardening for unrealistic inputs, and unmeasured cold-path/one-shot optimizations even when introduced and easy to fix.

- **✅ Do fully** when the finding is:
  - An **introduced** bug, meaningful hot-path/repeated-interaction/scaling performance regression, or wrong architecture that actively causes or enables bugs, broken invariants, or unnecessary complexity added by the change.
  - An **introduced** security issue, spec violation, or spec omission that merits action under the impact rules below.
  - A **pre-existing** bug, security issue, meaningful performance issue, or spec contradiction/omission directly related to or exposed by the reviewed change with real, practical impact.
- **🟡 Do partially** when any finding—including a **Bug**, **Performance**, or **Architectural** finding—mixes a concrete minimal fix (defect, race, broken invariant, meaningful performance cost, or prerequisite for another finding) with optional refactoring, speculative cleanup, or over-broad restructuring. State exact **Keep** and **Drop** boundaries.
- **❌ Reject for now** when a finding is pure style/simplification, speculative "cleaner/safer future architecture", a minor cosmetic nit, an unmeasured cold-path/modal-action optimization, defensive hardening for unrealistic inputs, a low-impact or unrelated pre-existing issue better deferred, a finding already resolved in newer edits, or a finding whose claimed impact does not hold up.

Apply the same pragmatic bar to security and spec findings—do not treat category labels as automatic must-fixes:

- **Security issues:** Never auto-prioritize a finding just because it is labeled security. Triage it like any other finding: weigh its real-world impact and how easily and realistically it can be triggered in practice.
- **Spec violations and omissions:** Treat severity as a spectrum based on concrete conflict, contract coverage, and impact:
  - Prioritize **higher** when the implementation contradicts an explicit spec, specs contradict each other, or the change introduces meaningful user-visible behavior, invariants, or persisted contracts omitted from the spec.
  - Prioritize **lower** when a spec is merely ambiguous, has minor wording drift, or omits an incidental/implementation detail with little practical harm.
  - State clearly whether the fix belongs in **code**, **spec**, or **both** (do not change working code just to satisfy an outdated or overly narrow spec).

## Verification

Evaluate each finding from its review evidence, not just its title. Trust concrete review evidence for clear-cut bugs and regressions; spot-check cited code only when a decision is borderline, a claim looks overstated or contradictory, or you need exact **Keep**/**Drop** boundaries for a `🟡` split.

When spot-checking code, inspect the **exact revision or snapshot** cited by the review (for example, via `git show <rev>:<path>` if the working tree is dirty or on another commit). If a finding is already fixed in newer working-tree edits, mark it `❌` and note that it is already resolved in the current tree rather than claiming the review was wrong. Preserve the review's origin attribution; if inspecting the reviewed revision disproves it, note the correction explicitly.

## Output format

Include **every** finding from the review in its original `#` order without renumbering or silently dropping rows, so IDs stay aligned with `inspect-code` and `handoff-review-findings`. If the input findings are unnumbered, number them sequentially; if origin is not provided and cannot be confirmed, use `❓`. Include `❓` (`Origin unconfirmed`) in the legend and summary only when such findings exist; triage unconfirmed-origin findings by concrete impact and note what baseline evidence is missing. Append `🔍` in the `Origin` cell (e.g., `🆕 🔍`) for any finding you directly re-audited against code, and include `· 🔍 Re-audited in code` in the legend only when present (keep `🔍` out of **Summary**). Keep **Summary** to numbers and emojis only (do not repeat the legend labels), and double-check that both the action counts and origin counts sum to the exact number of table rows.

Start the response with this structure:

**Legend:**
- **Action:** ✅ Do fully · 🟡 Do partially · ❌ Reject for now
- **Origin:** 🆕 Introduced by this change · 🏛️ Pre-existing *(add `· ❓ Origin unconfirmed` and/or `· 🔍 Re-audited in code` if present)*

**Summary:** **X** ✅ · **Y** 🟡 · **Z** ❌ (**A** 🆕, **B** 🏛️)

| # | Issue | Origin | Action | Rationale / Scope |
| ---: | --- | :---: | :---: | --- |
| 1 | Short title from the review | 🆕 🔍 | 🟡 | **Keep:** concrete fix needed now (reference related findings like `#8`). **Drop:** speculative refactor or unrelated cleanup. |
| 2 | Short title from the review | 🏛️ | ✅ | Concrete user-facing bug or measurable cost directly exposed by this change. |
| 3 | Short title from the review | 🆕 | ❌ | Evidence-based reason there is no real defect or meaningful gain. |

- In **Rationale / Scope**, do not repeat details already stated in the review—include only what explains the decision (the deciding factor, **Keep**/**Drop** boundaries, cross-finding dependencies, or newly verified code facts).
- For every **🟡 Partial** row, always state explicit `**Keep:** ... **Drop:** ...` boundaries.
- For every **❌ Reject** row, account for every concrete user-facing symptom claimed in the finding—briefly explain why each does not hold up, is merely cosmetic/minor, or is not worth fixing now (a minor symptom does not by itself justify `✅`).
- Mention cross-finding dependencies when fixing one finding solves or unblocks others.
- Link cited files only when needed to support a **Keep**/**Drop** boundary or a re-audit pushback (avoid repeating file links already listed in the review).
- End with an explicit ID list grouped by action emoji (using `none` for any empty bucket) so both actionable and rejected IDs are immediately visible for follow-up or handoff:
  - ✅ #2
  - 🟡 #1
  - ❌ #3
