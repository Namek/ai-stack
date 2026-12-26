---
name: peer-discuss
description: Run an explicit, read-only critical multi-round discussion across two independent peer subagents (isolated via a fresh moderator using the caller's model when nested delegation is supported; default effort medium). Accepts optional peer model name(s) (0, 1, or 2), effort, and round limit (default 4), reporting a single concise list of actionable issues/points marked as clear recommendations or debatable splits. Use only when explicitly invoked.
---

# Peer discuss

Run a critical, evidence-grounded 2-peer blind discussion on the latest topic, question, plan, or proposal in this thread (or whatever the user points to), then return a single concise, actionable list of issues or points—clearly distinguishing converged recommendations (with reasons) from debatable splits.

- **Explicit-only:** Activate only when explicitly invoked.
- **Orchestration & parameterization:** Follow [Peer orchestration](../_references/peer-orchestration.md) for Moderator isolation, strict read-only rules, model/effort selection, peer ground rules, anonymized relay, and failure handling.
- **Optional arguments:** Works with no arguments (`$peer-discuss`), or accepts:
  - **Model override(s) (fixed at 2 peers):** `0` model names (auto-select), `1` model name (Moderator's model + specified model), or `2` model names (the two specified models).
  - **Round cap (`R`):** Positive integer (`R >= 1`), defaulting to **4 rounds**; any user-specified round limit overrides `R` (reject `0` or negative values with a clear error).
  - **Effort:** Defaults to **`medium`** for every spawned model (Moderator + both peers); any user-specified effort overrides it.

## 1. Isolate orchestration in a fresh moderator

Prepare one concise, neutral, self-contained **topic brief** from the caller's context (subagents start with no parent history; never include secrets):
- The exact question, problem, or decision to evaluate, plus all relevant context and user constraints from this thread.
- Any existing proposal, design, or review in the thread—framed neutrally as a **candidate to stress-test**, not as an authoritative answer.
- Relevant file paths, spec paths, or Git refs so peers verify claims directly from primary sources.

Isolate the debate in 1 fresh Moderator (using the caller's model) per [Peer orchestration](../_references/peer-orchestration.md), passing the topic brief, resolved paths to this `SKILL.md` and [Peer orchestration](../_references/peer-orchestration.md), and any model, effort, and round-cap overrides, instructing it to read both files, execute Sections 2–4, and return **only** the clean final report (including verbatim peer thread links). Fall back to running Sections 2–4 directly if nested delegation is blocked.

## 2. Select two peer models and effort

Select **2** peer models (Peer A and Peer B) and configure effort (`medium` by default) per [Peer orchestration](../_references/peer-orchestration.md).

## 3. Run the blind debate (up to `R` rounds, default 4; limit hidden from peers)

Only the Moderator tracks the round cap `R` (positive integer `R >= 1`, default `4`, or the user-specified limit; reject non-positive values). **Do not mention any round limit or cap to peers** in Round 1 or intermediate rounds.

### Round 1 — Blind independent positions

Include the peer discussion ground rules from [Peer orchestration](../_references/peer-orchestration.md) in the Round 1 brief, plus:
- Focus on thorough analysis—do not pre-filter points for final-report formatting (the Moderator handles final filtering). Keep responses structured and, after Round 1, focus on deltas (briefly confirm newly agreed points and put detail on remaining open points with exact citations).

Spawn Peer A and Peer B **in parallel** with the exact same neutral topic brief + ground rules (shared workspace/checkout so both see local edits; use async execution when available so runs do not hit short wait timeouts). Wait for both initial responses before relaying anything between them. (If `R == 1`, proceed directly to Section 4.)

### Intermediate rounds (`2` through `R - 1`) — Faithful anonymized relay

Continue the same peer threads and relay responses faithfully, neutrally, and anonymously in parallel per [Peer orchestration](../_references/peer-orchestration.md).

- **Early stopping:** Stop before Round `R` as soon as both peers fully converge, **or** as soon as remaining disagreements stop narrowing across a round (both clearly understand each other's strongest case and the split reduces to a genuine tradeoff, risk tolerance, priority call, or missing user preference).

### Final round (Round `R`, only if reached and `R > 1`)

Only if the debate reaches Round `R` without converging or stopping earlier, explicitly tell both peers alongside the Round `R - 1` relay: *"This is the final round. Wrap up the discussion now: state your final concrete recommendations (with brief reasons) and clearly state any remaining unresolved disagreements and their crux."* After receiving both Round `R` responses, stop and synthesize.

## 4. Failure handling and final report

Apply the failure-handling rules in [Peer orchestration](../_references/peer-orchestration.md). The **Moderator** (not the debate peers) owns all final filtering, deduplication, prioritization, and formatting—keep the final report tight, self-contained, and directly actionable (do **not** dump raw transcripts and do **not** split agreements and recommended steps into separate lists):

1. **Header:**
   - Status (`Complete` or `Partial — <reason>`), rounds held (`N/R`), Moderator and Peer models + effort (disclosing if same-family or same-model fallback was used), verbatim thread link(s) when exposed by the host, and item counts (`X clear recommendations, Y debatable`).
2. **Unified numbered list (`### Issues & Recommendations`, or `### Points & Recommendations` for open-ended decisions):**
   - **Actionable items only:** Do **not** list agreements or comments on things that are not actionable (nothing to change / already good as-is)—not even as trailing clauses inside actionable items—**unless the user explicitly asked for an answer on that point**. If nothing needs changing and no explicitly asked questions remain, write `No changes or open decisions recommended.`
   - **One atomic issue per item (at most 3 short sentences per item):** Put the issue/reason and its recommended action together in the same numbered item so the reader never has to cross-reference two lists. Split distinct or loosely related fixes into separate numbered items rather than cramming multiple issues into one run-on, multi-clause sentence (group only when fixes share the exact same root cause and edit).
   - **Order & tags:** Number continuously, listing `✅` items first (by priority/impact), followed by `⚖️` items:
     - `N. ✅ **<Short title>**` *(clear recommendation — both peers converged)*: State the concise **reason** (1–2 sentences, mentioning a position shift only if material), followed by **`Recommendation:`** the concrete step to take (noting if optional/preference-based).
     - `N. ⚖️ **<Short title>**` *(debatable — unresolved disagreement between peers)*: State the **crux**, each peer's core position labeled by model name, and the specific call needed from the user (at most 3 sentences total).
