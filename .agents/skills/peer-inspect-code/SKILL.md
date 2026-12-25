---
name: peer-inspect-code
description: Run inspect-code independently across multiple peer models (default 2, parameterizable) via a fresh moderator, merge and deduplicate findings, run a conditional 1-round anonymized discussion only if contradictions or disputed overlaps exist, and return one unified inspect-code report. Use only when explicitly invoked.
---

# Peer inspect code

Run independent, read-only code reviews across multiple peer models by having each peer invoke `inspect-code` directly (never duplicating `inspect-code`'s rules here), then merge and deduplicate their reports in a fresh Moderator—triggering a focused peer discussion (default 1 round) **only** if possible contradictions or disputed overlaps appear.

- **Explicit-only:** Activate only when explicitly invoked.
- **Orchestration & parameterization:** Follow [Peer orchestration](../_references/peer-orchestration.md) for Moderator isolation, strict read-only rules, peer count/model/effort selection, anonymized relay, and failure handling.
- **Optional arguments:** Works with no arguments (`$peer-inspect-code`), or accepts any combination of:
  - Any `inspect-code` target, comparison range, branch, uncommitted-only flag, or path restriction.
  - **Peer count (`N`) and/or model override(s):** Default **`2` peers**; accepts an explicit count (`N >= 2`) and/or `0`, `1`, or `2+` model names per [Peer orchestration](../_references/peer-orchestration.md).
  - **Effort:** Defaults to **`medium`** on Moderator and all peers.
  - **Discussion round cap (`R`):** Defaults to **`1` round** (used **only** when the Moderator detects possible contradictions or disputed overlaps; `0` skips discussion and merges directly).

## 1. Isolate orchestration in a fresh Moderator

Prepare one concise, neutral brief from the caller's context (subagents start with no parent history; never include secrets):
- The user's exact review target, comparison semantics, and path restrictions (or note that none were specified so `inspect-code`'s checkout default applies).
- Relevant intent, constraints, and spec/change references from this thread—framed neutrally.
- Any peer count, model override(s), effort, and discussion round cap `R` (default `1`).

Spawn 1 fresh Moderator using the caller's model per [Peer orchestration](../_references/peer-orchestration.md), instructing it to execute Sections 2–5 and return **only** the clean final report (including verbatim peer thread links). The Moderator spawns only the `N` peer reviewers (no extra subagents for moderation or merging). Fall back to running Sections 2–5 directly if nested delegation is blocked.

## 2. Run blind independent `inspect-code` passes in parallel

Select `N` peer models (default `2`) and effort per [Peer orchestration](../_references/peer-orchestration.md), then spawn all `N` peers **in parallel** on the shared workspace/checkout (async when available). Wait for all peers to finish before comparing or relaying anything.

Give every peer the exact same brief instructing it to:
- Stay strictly read-only per [Peer orchestration](../_references/peer-orchestration.md) and never start recursive peer debates.
- Invoke the **`inspect-code`** skill directly (using the environment's skill syntax such as `$inspect-code` or `/inspect-code`, or reading the sibling [inspect-code](../inspect-code/SKILL.md) skill file next to `peer-inspect-code` if skill invocation syntax is not expanded automatically—do not hardcode a repo-local `.agents/skills/` path) on the provided target/scope, path restrictions, and context.
- **Specialist delegation authorized:** Explicitly authorize each peer to spawn `inspect-code`'s own read-only specialist subagents (up to 4 specialists per `inspect-code`, following `inspect-code`'s no-recursive-delegation and read-only rules).
- Return its full, unmodified `inspect-code` report.

**Scope & ambiguity guard:** If peers cannot proceed because the target is genuinely ambiguous (e.g., an unresolved linked-worktree parent), stop and surface the clarification question to the user rather than guessing. Before merging, verify all peers inspected the same resolved scope (pinned base/target commit IDs and uncommitted snapshot); if snapshots or resolved bases diverge, flag the discrepancy explicitly rather than silently combining incompatible states.

## 3. Merge, deduplicate, and detect possible contradictions

Inspect all returned `inspect-code` reports together:

- **Deduplicate:** Group findings that point to the same underlying defect or root cause across peers.
- **Detect items needing discussion:** Flag any finding or group where peers possibly contradict or conflict with each other, including:
  - Conflicting conclusions on whether an issue is real or materially impactful (including when one peer's coverage explicitly confirms behavior as correct while another flags it as a defect).
  - Conflicting diagnosis, root cause, or severity/category for the same underlying issue.
  - Conflicting origin attribution (`Introduced`, `Pre-existing`, or `Origin unconfirmed`) for the same finding.
  - Mutually incompatible or conflicting `Fix` or `Spec change` recommendations.
  - Ambiguous potential duplicates where it is unclear whether two findings share one root cause or are distinct issues.
- **Uncontested items:** Clean duplicates that agree in substance and distinct non-contradicting findings reported by a single peer do **not** require discussion.

## 4. Conditional focused discussion (default `R = 1` round, only when needed)

- **Skip when clean:** If Section 3 found no possible contradictions or disputed overlaps—or if `R == 0`—skip discussion (`0` rounds held) and proceed directly to Section 5.
- **Run targeted discussion:** Otherwise, continue the **same peer threads** in parallel per [Peer orchestration](../_references/peer-orchestration.md) (including its peer discussion ground rules and anonymized verbatim relay):
  - Relay **only** the contested/possibly contradicting items—quoting each peer's relevant finding or coverage claim verbatim and anonymized (no model names or agent labels), with the specific point to resolve (validity, root cause, origin, fix conflict, or duplicate grouping). Do **not** dump uncontested findings.
  - **When `R == 1` (default):** Tell peers explicitly this is a single resolution round: verify each contested point directly against the code and specs (strictly read-only) and return a concise final position—conceding cleanly if refuted, refining if aligned, or stating the exact crux if still disagreed.
  - **When `R > 1` (user override):** Hide the round cap until Round `R`, stop early once contested items converge or stop narrowing, and add the final-round wrap-up prompt only if Round `R` is reached.

## 5. Final merged report

Handle peer or Moderator failures per [Peer orchestration](../_references/peer-orchestration.md). Return a single merged report that **preserves `inspect-code`'s exact report structure** (`Reviewed scope`, `Related specs and spec changes`, `## Introduced issues`, `## Pre-existing issues`, `## Coverage`, `**Performance coverage:**`, subgroup and within-subgroup area ordering, continuous renumbering from `1` with no gaps, and finding fields—so downstream skills like `triage-review-findings` and `handoff-review-findings` work unchanged), adding only this multi-peer layer:

1. **Peer header (at the top, above `Reviewed scope`):**
   - Status (`Complete` or `Partial — <reason>`), peers (`N`), discussion rounds held (`0` if uncontested, or `M/R`), Moderator and Peer models + effort (disclosing any same-family/same-model fallback or unsupported effort options), verbatim peer thread link(s) when exposed by the host, and finding counts (`X total: A consensus, B single-peer, C disputed`).
2. **Reconciled findings:**
   - Merge agreed duplicates into one entry combining the strongest base/target evidence and citations across supporting peers.
   - Drop findings conclusively refuted and conceded during discussion.
   - Retain supported uncontested single-peer findings without presenting them as multi-peer consensus.
   - Add a concise **`Peers:`** bullet inside each finding:
     - `- **Peers:** ✅ Consensus (<Model A>, <Model B>, ...)` when multiple peers independently reported or converged on the finding.
     - `- **Peers:** <Model A>` when reported by one peer with no contradiction.
     - `- **Peers:** ⚖️ Disputed — <crux> (**<Model A>:** <position>; **<Model B>:** <position>)` when a contradiction remained unresolved after discussion, stating the specific call needed from the user.
3. **Merged coverage:** Combine checked areas, workloads, measurements, and remaining gaps across all peers (noting any peer-specific gaps or partial-run failures).
