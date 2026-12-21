---
name: handoff-plan
description: Hand off a plan or design changes to another chat in one initial message, independently verify the result (with OpenSpec guardrails), and push back until requirements are met.
---

# Handoff plan

Extract the latest agreed plan or design decisions from this thread (or referenced plan), respecting any subset the user names. Resolve any undecided or contradictory points with the user before handing off.

Once the plan, target chat, and OpenSpec handling are clear, run the handoff, discussion, and verification follow-ups without re-confirming. Request platform approval for the whole run where possible.

This chat stays read-only (avoid mutating checks); the implementor chat makes all changes. Target chat: use the chat (or new chat) the user names; otherwise, if this is a side chat, use its parent chat (ask if you cannot identify it); otherwise start one new chat. Create any new chat in the same repository checkout (exact worktree if in one), and only after pre-handoff checks pass.

## OpenSpec check

Skip if the user explicitly opted out of OpenSpec. Otherwise read [OpenSpec conventions](../_references/openspec.md) and inspect the target checkout:

- Proceed if the user requested a supported, unambiguous OpenSpec action, or if exactly one relevant open change exists and is **tasks-complete** (update it).
- Otherwise, pause, report the exact state found, and offer only applicable options: (1) propose a new spec change *(if OpenSpec is initialized)*, (2) **reopen** `<archived-change>` *(if a relevant/recent archived change exists)*, (3) update `<open-change>` *(if open change(s) exist; clarify scope if tasks are unfinished)*, (4) proceed without OpenSpec, or (5) stop.

## Workflow

1. **Hand off:** Send the entire agreed plan in one concise, self-contained message with key rationale, constraints, and the target checkout/worktree (stage only if explicitly asked, verifying each stage first). When OpenSpec applies, follow **Plan → review → apply**: delegate the planning action (propose, update, or **reopen** + update) forbidding archiving/syncing, review the spec artifacts against the plan and resolve any gaps, then instruct the implementor to apply the change.
2. **Verify independently:** Inspect the actual changes in the target checkout (commits since handoff, working-tree diffs, and non-ignored untracked files) against every agreed requirement, run relevant checks, and—when OpenSpec applies—verify code, `tasks.md`, and the spec change align and were not archived/synced early.
3. **Discuss & push back:** Push back with concrete evidence on unmet requirements, regressions, scope creep, or unjustified deviations from explicit design decisions (ignore harmless internal details). Accept technically proven adjustments that preserve the user's intent, and re-verify after each response. Escalate to the user only for genuine user/product decisions, external blockers, or a gap unresolved after 2–3 pushbacks without progress. If OpenSpec applies and archiving/syncing was explicitly requested, trigger and verify it only after final verification passes (across all stages).

## Final report

Keep it concise (3–6 short lines when clean; no subsections, no file-by-file recap, no full CLI commands):

- **Outcome** (`Done` / `Partial` / `Blocked`), implementor chat, and pushback count. If pushbacks occurred, list each as a short one-sentence bullet describing what it was about.
- One-line summary of checks passed (note skipped checks only if a relevant check could not run) and OpenSpec status if applicable.
- Include **Accepted deviations** (with reasons) or **Blockers / remaining work** only when non-empty.
