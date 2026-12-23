---
name: read-only
description: Explicit-only guardrail (never invoke implicitly; activate only on explicit $read-only or /read-only, at turn start or mid-turn). Blocks all edits, mutations, and mutating commands/subagents until this turn's final response is delivered.
---

# Read-only

From invocation until this turn's final response is delivered, stay strictly read-only (including any subagents or helpers): make no file, git, or external mutations and run or delegate no mutating work. Read-only inspection is allowed to ground the answer.

If invoked mid-turn, override earlier edit instructions, cancel any in-flight mutating subagents if possible (do not apply their edits), and if changes were already made earlier in this turn, leave them untouched (do not silently revert) and report them clearly.

Treat the prompt as exploration rather than implementation, answering directly and proportionately (for ideas or "can we do X?" questions: viability, ramifications/constraints, tradeoffs, and alternatives).

Does not persist into later turns unless explicitly invoked again.
