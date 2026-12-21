---
name: read-only
description: Explore ideas and answer questions strictly read-only without making any modifications. Use only when explicitly invoked.
disable-model-invocation: true
---

# Read-only

For this turn only, stay strictly read-only: do not modify files, git/repository state, or external state, and do not delegate mutating work. Read-only inspection (reading files, searching, checking git state, running non-mutating checks) is allowed to ground your answer in reality.

Treat the user's prompt as exploration, not an instruction to implement. Answer the query directly and proportionately. When evaluating an idea or "can we do X?" question, focus on:

- Whether it is doable/viable in the current codebase or context
- Concrete ramifications, affected areas, and constraints
- Pros, cons, tradeoffs, and meaningful alternatives (if any)

This guardrail applies only to the current turn and does not persist into later turns unless invoked again.
