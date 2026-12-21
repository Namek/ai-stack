# Performance review

Trace from changed user actions or other entry points through affected calls and data flow, using surrounding code as needed to assess cost. Identify representative workloads, realistic upper sizes, execution frequency, and which input dimensions drive work. Include concrete optimization opportunities in directly affected paths as well as regressions.

Use these patterns as investigation prompts. A construct that looks expensive needs a supported workload and cost explanation before it becomes a finding.

| Pattern | What to investigate | Useful evidence |
| --- | --- | --- |
| Repeated recomputation | Full rebuilds, parsing, serialization, sorting, or calculations repeated with unchanged inputs or discarded results. | Count expensive calls per action and identify which inputs actually changed. |
| Excessive invalidation | One update triggers work for unaffected objects, repeated notifications, rendering, or layout. | Compare changed objects with invalidated or rebuilt objects; count downstream passes. |
| Frequent handlers | Pointer movement, scrolling, typing, timers, or per-item callbacks perform work whose cost accumulates with event frequency. | Trace calls per event and per interaction; measure allocations or duration for a representative sequence. |
| Nested traversal | Repeated searches, joins, enumeration, or collection scans multiply work as inputs grow. | Identify size variables and operation counts; compare representative small and large inputs to check growth. |
| Copies and temporary allocations | Materialized collections, strings, buffers, or serialization create unnecessary copies in repeated paths. | Measure allocated bytes and allocation counts per operation; distinguish useful output from temporary data. |
| Retained memory | Caches, subscriptions, queued work, or lifecycle ownership retain data beyond its useful lifetime. | Repeat the lifecycle and inspect retained objects, resource counts, or cache growth after intended cleanup. Allocation rate alone does not prove a leak. |
| Blocking operations | Synchronous I/O, lock contention, waits, or repeated round trips delay an interactive or otherwise latency-sensitive path. | Trace execution context and dependencies; inspect request counts, wait time, or time spent blocking that path. |

## Establish evidence

Follow repository guidance for tests and instrumentation. Use focused counters, allocation measurements, or benchmarks suited to the suspected cost. State the workload, input sizes, configuration, and measurement limits. Use stable work counts or growth bounds when noisy wall-clock timing cannot establish the claim.

When comparing base and target, use equivalent inputs, execution conditions, and required outputs. Account for added functionality: necessary new work is not itself a regression.

Measure uncertain claims or tradeoffs. If execution is unavailable, report supported structural costs with explicit assumptions and label unmeasured impact; put unsupported suspicions in coverage gaps, and do not report cold-path allocations or negligible costs merely to fill the report.

For supported findings, note concrete tradeoffs such as cache invalidation, extra retained memory, or moving work to another phase. Even with no confirmed findings, return the inspected paths and workloads, distinguishing measured results, code-inspection conclusions, and untested assumptions (plus why measurements were skipped or unavailable).
