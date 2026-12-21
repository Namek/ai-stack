# OpenSpec conventions

Shared terms and rules for skills working in OpenSpec repositories.

- **Routing:** Delegate OpenSpec actions through the `openspec` router skill (v2.2.0+, using the environment's syntax like `$openspec` or `/openspec`) with plain intent (propose, update change, apply change, archive and sync); fall back to the matching `openspec-*` skill (e.g., `openspec-update-change`, not the CLI `openspec update`) if the router is not installed.
- **Plan → review → apply:** Keep OpenSpec's stop-for-review boundary—do not override it. After the implementor proposes or updates a change, the steering chat reviews the spec artifacts first, then instructs the implementor to apply the change via `openspec`.
- **Archiving:** Never archive or sync unless explicitly requested by the user, and only after verification passes.
- **Tasks-complete:** An open change under `openspec/changes/<name>/` whose `tasks.md` exists with at least one task and no unchecked items.
- **Reopening an archived change:** Not built into OpenSpec—if synced, revert **only** its main-spec sync deltas (never code commits; stop and escalate if not cleanly separable or later spec commits overlap), move `openspec/changes/archive/YYYY-MM-DD-<name>/` back to `openspec/changes/<name>/` (stripping the date prefix), then update it via `openspec`.
