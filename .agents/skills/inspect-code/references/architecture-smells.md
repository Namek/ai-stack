# Architecture smells

A smell is a hypothesis, not a quota: establish a concrete consequence for correctness, ownership, maintainability, reuse, or performance before reporting it—naming a smell alone is insufficient. Respect applicable repository standards and constraints, preserve useful boundaries, choose complete corrections that maintain intended behavior, security, and performance, and measure uncertain performance tradeoffs.

| Smell | What to investigate | Possible remedy |
| --- | --- | --- |
| Mysterious Name | Names hide a unit's role, units, or meaning from callers. | Rename around domain intent. If no clear name fits, clarify or separate the responsibilities. |
| Duplicated Code | Equivalent rules are implemented separately and must change together. | Share the implementation under a coherent owner when both uses represent the same concept. Keep merely similar code independent. |
| Feature Envy | A function assembles decisions by repeatedly querying another owner's internals. | Move the decision behind that owner's API or pass an appropriate value or operation, preserving layering and ownership. |
| Data Clumps | The same related values recur as parameter groups with shared invariants. | Introduce a cohesive value object when it expresses a real concept. Keep unrelated parameters separate. |
| Primitive Obsession | Raw strings or numbers repeatedly encode validation, units, identifiers, or constrained domain states. | Use a meaningful value type with shared validation where it prevents mistakes. Account for allocation and interoperability costs. |
| Repeated Switches | Multiple sites dispatch on the same domain variants and require coordinated updates. | Consolidate the decision in a shared function or map. Consider polymorphism when it fits the ownership and variation. |
| Shotgun Surgery | Changing one conceptual rule requires edits across scattered modules. | Give the rule a coherent owner and route callers through it. Distinguish duplication from necessary updates across contracts and layers. |
| Divergent Change | One module mixes responsibilities that evolve for unrelated reasons. | Separate responsibilities at stable boundaries with clear contracts. Avoid fragments that need constant coordination. |
| Speculative Generality | Extension points, parameters, or abstractions have no current requirement or demonstrated use. | Remove or simplify unsupported parts while preserving required compatibility and existing consumers. |
| Message Chains | Callers navigate internal relationships to obtain behavior, coupling them to object layout. | Expose an operation or result at the appropriate boundary. A fluent pipeline alone does not establish this problem. |
| Middle Man | A wrapper forwards calls without useful policy, adaptation, encapsulation, or dependency isolation. | Remove the unnecessary hop. Retain boundaries that enforce contracts, isolate dependencies, or support required substitution. |
| Refused Bequest | A subtype suppresses inherited operations or cannot honor the base contract. | Use composition, narrower contracts, or a revised hierarchy that restores valid substitution. |
| Dead or Leftover Code | Code, exports, types, flags, branches, or debug/temporary artifacts are unused or left orphaned after edits or refactors. | Remove once verified to have no remaining static, dynamic, or external consumers and no required compatibility contract. |
| Reinvented or Unnecessary Dependency | Custom code or a newly added or avoidable third-party library duplicates capabilities already provided by the target standard library, platform, or an existing repo utility. | Replace with the standard library/platform API (or existing repo utility) when supported by the project's target version and when it preserves correctness, security, clarity, and performance without clashing with an established repo standard. |
