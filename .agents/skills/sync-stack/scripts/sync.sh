#!/usr/bin/env bash
set -euo pipefail

force=0
[[ "${1:-}" == "--force" || "${1:-}" == "-f" ]] && force=1

# Resolve repo root through any symlinks
repo="$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && cd ../../../.. && pwd -P)"
[[ -e "$repo/.git" ]] || exit 0

# Warm cache: exit silently if .git/FETCH_HEAD (or .git/HEAD on fresh clone) is within TTL
ttl="${NAMEK_STACK_SYNC_TTL_HOURS:-6}"
[[ "$ttl" =~ ^[0-9]+$ ]] || ttl=6
stamp="$repo/.git/FETCH_HEAD"; [[ -f "$stamp" ]] || stamp="$repo/.git/HEAD"
if [[ "$force" -eq 0 && -f "$stamp" ]]; then
  mtime="$(stat -c %Y "$stamp" 2>/dev/null || stat -f %m "$stamp" 2>/dev/null || echo 0)"
  (( $(date +%s) - mtime < ttl * 3600 )) && exit 0
fi

# Fetch only (never touches working tree or index)
export GIT_TERMINAL_PROMPT=0
if ! git -C "$repo" -c http.lowSpeedLimit=1000 -c http.lowSpeedTime=8 fetch --quiet origin >/dev/null 2>&1; then
  echo "namek-stack: update check skipped (offline or fetch failed)."
  exit 0
fi

branch="$(git -C "$repo" symbolic-ref --quiet --short HEAD 2>/dev/null || true)"
upstream="$(git -C "$repo" rev-parse --abbrev-ref --symbolic-full-name '@{u}' 2>/dev/null || echo origin/main)"

counts="$(git -C "$repo" rev-list --left-right --count "HEAD...$upstream" 2>/dev/null || true)"
[[ -n "$counts" ]] || exit 0
read -r ahead behind <<< "$counts"
old="$(git -C "$repo" rev-parse --short HEAD 2>/dev/null || echo unknown)"

if (( behind == 0 )); then
  (( force )) && echo "namek-stack: already up to date ($old)."
  exit 0
fi

# Non-destructive guards: never modify or remove local changes
if [[ "$branch" != "main" ]]; then
  where="${branch:+on branch '$branch'}"; where="${where:-detached HEAD}"
  echo "namek-stack: $behind commit(s) behind $upstream (skipped auto-pull: $where in $repo)."
  exit 0
fi
if ! status="$(git -C "$repo" status --porcelain -uall 2>/dev/null)"; then
  echo "namek-stack: $behind commit(s) behind $upstream (skipped auto-pull: could not verify working tree status in $repo)."
  exit 0
fi
if [[ -n "$status" ]]; then
  echo "namek-stack: $behind commit(s) behind $upstream (skipped auto-pull: local changes present in $repo)."
  exit 0
fi
if (( ahead > 0 )); then
  echo "namek-stack: diverged from $upstream ($ahead ahead, $behind behind; skipped auto-pull in $repo)."
  exit 0
fi

# Safe fast-forward only
if ! git -C "$repo" merge --ff-only --no-overwrite-ignore --quiet "$upstream" >/dev/null 2>&1; then
  echo "namek-stack: $behind commit(s) behind $upstream (skipped auto-pull in $repo)."
  exit 0
fi

new="$(git -C "$repo" rev-parse --short HEAD 2>/dev/null || echo unknown)"
added="$(git -C "$repo" diff --name-only --diff-filter=A "$old..$new" -- '.agents/skills/*/SKILL.md' 2>/dev/null |
  awk -F/ 'NR>1{printf ", "} {printf "%s", $3}' || true)"

if [[ -n "$added" ]]; then
  echo "namek-stack: updated $old -> $new (new skill(s): $added; restart session to refresh skill menus)."
else
  echo "namek-stack: updated $old -> $new."
fi
