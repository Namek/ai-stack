# Peer orchestration

Shared orchestration, parameterization, model selection, relay, and failure-handling rules for multi-peer skills (such as `peer-discuss` and `peer-inspect-code`).

## Parameterization

Skills using this reference accept any combination of the following optional overrides alongside skill-specific arguments:

- **Peer count (`N`):** Defaults to **`2`**. Skills that support variable peer counts accept an explicit `N >= 2` or `k >= 2` model names (setting `N = k`); fail and report the conflict if both an explicit count and a mismatched list of model names are given. Skills fixed at 2 peers reject more than 2 model names.
- **Model override(s):**
  - **`0` model names (auto-select):** Select `N` models dynamically (see below).
  - **`1` model name:** Set Peer 1 to the **Moderator's (caller's) model**, Peer 2 to the specified model, and (if `N > 2`) auto-select the remaining `N - 2` slots without repeating already chosen families/models where possible.
  - **`k >= 2` model names:** Resolve and use those exact `k` models (duplicates are allowed when explicitly requested as independent instances).
- **Effort:** Defaults to **`medium`** on every spawned model (Moderator + all peers); any user-specified effort overrides it.
- **Round cap (`R`):** Controlled by each skill's default and overridden by any user-specified round limit.

## Strictly read-only

Neither the caller, Moderator, spawned peers, nor any helper subagents they spawn may write/edit files (including temp files), modify Git state, make external mutations, or run mutating commands during the run. Read-only inspection (local files, specs, docs, Git history, web/online research) is allowed. Peers may spawn strictly read-only helper subagents when helpful, provided those helpers follow the same no-writes rule and never start recursive peer debates. Enforce read-only rules in briefs—do **not** use narrow approval-pausing runtime modes as a substitute.

## Fresh Moderator isolation

Prepare one concise, neutral, self-contained brief from the caller's context (subagents start with no parent history; never include secrets).

- **Preferred (when nested delegation is supported, e.g., T3 Code):** Spawn **1 fresh Moderator subagent using the caller's model** at the configured effort (default `medium`, shared workspace), explicitly authorizing it to spawn and coordinate the peer subagents. Pass the brief intact along with resolved paths to the invoking skill's `SKILL.md` and this reference (instructing the Moderator to read both before executing its assigned sections), plus all user overrides (peer count, model overrides, effort, round cap, and any skill-specific arguments), and instruct the Moderator to return **only** the clean final report (including verbatim peer thread links) so intermediate peer transcripts never pollute the caller's context.
- **Fallback (when nested delegation is unsupported/blocked—e.g., standalone harnesses with depth-1 subagents, or if the Moderator reports it cannot spawn children):** The caller runs peer orchestration directly.
- **No delegation available:** If the environment cannot spawn subagents at all, tell the user and stop—never fake independent peers locally.

When a fresh Moderator ran the workflow, the caller presents the Moderator's final report directly to the user without pulling intermediate peer reasoning into its own reply.

## Dynamic model and effort selection

Inspect available delegation capabilities and model catalogs first (e.g., `orchestrator_capabilities` in T3 Code, or native subagent options). Never hardcode stale model IDs.

- **Unavailable explicit model or provider:** If any user-specified provider or model is unavailable, report what is unavailable and stop—never silently substitute another model.
- **Auto-selection:**
  1. **Cross-family first (when cross-provider delegation is available):** Pick the **newest top-tier / flagship reasoning model** from distinct enabled model families (preferring different providers first) up to `N`. Avoid lowest-tier, mini/lite/fast/budget variants, specialized orchestrator/wrapper entries, and outdated generations (do not pick an older generation just to force another family).
  2. **Same-family / catalog fallback:** If fewer than `N` qualifying families exist, fill remaining slots with the newest distinct models above the lowest tier in the available catalog. If fewer than `N` qualifying models exist in total, spawn fresh independent instances of the qualifying model(s). Always disclose same-family or same-model fallback in the final report.
- **Effort option:** Inspect each selected model's supported options (Moderator + all peers) and set its effort/thinking parameter (e.g., `reasoningEffort`, `thought_level`, `effort`, or harness equivalent) to `"medium"` (or the user-specified effort) whenever supported. If a model exposes no effort option or does not support the requested level, note that in the final report instead of guessing an invalid option key.

## Peer discussion ground rules and anonymized relay

Include these ground rules whenever peers engage in discussion/cross-examination:

- Stay strictly read-only (no writes, temp files, Git changes, external mutations, or mutating commands; any read-only helpers follow the same rule and never run recursive debates).
- Be critical and fact-based: verify every checkable claim against primary sources (files, specs, docs, tool behavior, runtime checks, or research) instead of arguing from speculation, intuition, or rhetoric; challenge weak logic, hidden assumptions, and edge cases, and explicitly label any non-factual split as a design/risk tradeoff.
- Resist sycophancy: only change a prior position when another peer provides concrete evidence or a logical refutation that exposes a real flaw—never yield merely to match tone or confidence. Concede cleanly and explicitly when proven wrong.
- Do not aim for or manufacture disagreements: aim for the strongest joint answer, resolve wording/framing differences into agreements, and keep a disagreement only when you genuinely cannot agree.

When relaying across discussion rounds:

- **Continue the same peer threads** (e.g., `t3_thread_send` on each child thread, or native subagent follow-up) so peers retain full context.
- **Relay faithfully and anonymously in parallel:** Pass peer responses/excerpts **verbatim** and anonymized (`"Another independent reviewer responded:"`—no model names or agent labels, stripping only identifying headers if any). Do **not** summarize, paraphrase, or smooth over critiques, caveats, or citations; trim obvious boilerplate only if a response exceeds tool payload limits.
- **Stay neutral:** Do not take sides. Only inject a brief factual clarification if peers missed an explicit constraint from the initial brief.

## Failure handling

Always return a report—never leave the user empty-handed:

- **Peer failure or timeout:** If a peer fails or times out, do not silently substitute another model and do not present surviving peer output as full consensus. Still return a report marked `Partial — <reason>` stating what failed plus whatever peers/rounds completed.
- **Moderator failure:** If the Moderator fails to spawn nested peers because the harness blocks nested delegation, the caller falls back to coordinating the peers directly. If the Moderator fails for another reason, the caller still reports the failure and any partial output clearly to the user.
