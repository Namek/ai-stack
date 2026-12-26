---
name: handoff-review-findings
description: Send code review findings to another chat one at a time (in priority order when specified), verify each outcome, and report pushbacks using the original finding IDs.
---

# Handoff review findings

When the user invokes this skill, use the findings they name or all agreed open findings from the current review if they name none, excluding rejected or deferred ones. Respect any limits or ordering overrides. When priorities are specified and not overridden, process findings highest priority first, following any stated fix order; otherwise process them in the order given. When the user's request covers the findings and fixer chat, proceed with the handoffs and verification follow-ups without asking them to confirm again. If the platform requires separate approval, request it for the whole run where possible.

The review chat stays read-only and verifies each outcome. The other chat makes the fixes.

If this is a side chat, use its parent chat. Ask the user for the parent if you can't identify it. If this chat has no parent, start one new chat in the same repository checkout, using the exact worktree if the review is in one.

1. Send one finding with its original number or identifier, the target checkout, the affected code, the evidence, and the expected outcome (including any agreed partial scope).
2. Wait for the fixer to report what changed or why no change was needed. Check the code and run relevant checks to verify the result independently.
3. If the finding remains unresolved, send it back with the original identifier and explain what still needs to be addressed. Verify again after each response. Move to the next finding only when you confirm the fix or confirm that no change is needed.

## Final report

Use a Markdown table with `Finding | Status | Outcome`. Keep the original finding IDs. Combine the independently verified status and pushback count in one cell, such as `✅ Fixed · ↩ 2` or `⚠️ Partial · ↩ 0`.

- **✅ Fixed** when the complete fix was verified.
- **⚠️ Partial** when some improvement was verified and a gap remains.
- **❌ Not fixed** when verification confirmed the issue persists without meaningful improvement.
- **✅ Already fixed** when the fix was verified to have been in place before the handoff.
- **➖ No change needed** when the finding was verified to be obsolete or otherwise inapplicable.
- **⏸️ Unverified** when verification is pending or blocked.

Keep the outcome brief and give the reason for any finding closed without changes. Report total pushbacks below the table and use the same ↩ symbol so the per-finding counts are clear. If work was blocked, state what blocked it and which findings remain open.
