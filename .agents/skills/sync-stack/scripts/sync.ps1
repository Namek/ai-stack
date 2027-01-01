param([switch]$Force)

$ErrorActionPreference = 'Continue'

# Resolve repo root (following junction if invoked via ~/.agents/skills/namek-stack)
$skills = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$target = (Get-Item -LiteralPath $skills -Force -ErrorAction SilentlyContinue).Target
if ($target) { $skills = (@($target)[0] -replace '^\\\\\?\\', '') }
$repo = Split-Path -Parent (Split-Path -Parent $skills)
if (-not (Test-Path -LiteralPath "$repo\.git")) { exit 0 }

# Warm cache: exit silently if .git/FETCH_HEAD (or .git/HEAD on fresh clone) is within TTL
$ttl = if ($env:NAMEK_STACK_SYNC_TTL_HOURS -match '^\d+(\.\d+)?$') { [double]$env:NAMEK_STACK_SYNC_TTL_HOURS } else { 6 }
$stamp = @("$repo\.git\FETCH_HEAD", "$repo\.git\HEAD") | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
if (-not $Force -and $stamp -and ((Get-Date) - (Get-Item -LiteralPath $stamp).LastWriteTime).TotalHours -lt $ttl) {
    exit 0
}

# Fetch only (never touches working tree or index)
$env:GIT_TERMINAL_PROMPT = '0'
$null = git -C $repo -c http.lowSpeedLimit=1000 -c http.lowSpeedTime=8 fetch --quiet origin 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Output 'namek-stack: update check skipped (offline or fetch failed).'
    exit 0
}

$branch = (git -C $repo symbolic-ref --quiet --short HEAD 2>$null)
$upstream = (git -C $repo rev-parse --abbrev-ref --symbolic-full-name '@{u}' 2>$null)
if ($LASTEXITCODE -ne 0 -or -not $upstream) { $upstream = 'origin/main' }

$counts = (git -C $repo rev-list --left-right --count "HEAD...$upstream" 2>$null)
if ($LASTEXITCODE -ne 0 -or $counts -notmatch '^(\d+)\s+(\d+)$') { exit 0 }
$ahead, $behind = [int]$Matches[1], [int]$Matches[2]
$old = (git -C $repo rev-parse --short HEAD 2>$null)

if ($behind -eq 0) {
    if ($Force) { Write-Output "namek-stack: already up to date ($old)." }
    exit 0
}

# Non-destructive guards: never modify or remove local changes
if (-not $branch -or $branch -ne 'main') {
    $where = if ($branch) { "on branch '$branch'" } else { 'detached HEAD' }
    Write-Output "namek-stack: $behind commit(s) behind $upstream (skipped auto-pull: $where in $repo)."
    exit 0
}
$status = git -C $repo status --porcelain -uall 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Output "namek-stack: $behind commit(s) behind $upstream (skipped auto-pull: could not verify working tree status in $repo)."
    exit 0
}
if ($status) {
    Write-Output "namek-stack: $behind commit(s) behind $upstream (skipped auto-pull: local changes present in $repo)."
    exit 0
}
if ($ahead -gt 0) {
    Write-Output "namek-stack: diverged from $upstream ($ahead ahead, $behind behind; skipped auto-pull in $repo)."
    exit 0
}

# Safe fast-forward only
$null = git -C $repo merge --ff-only --no-overwrite-ignore --quiet $upstream 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Output "namek-stack: $behind commit(s) behind $upstream (skipped auto-pull in $repo)."
    exit 0
}

$new = (git -C $repo rev-parse --short HEAD 2>$null)
$added = @(git -C $repo diff --name-only --diff-filter=A "$old..$new" -- '.agents/skills/*/SKILL.md' 2>$null |
    ForEach-Object { ($_ -split '/')[2] })

if ($added.Count -gt 0) {
    Write-Output "namek-stack: updated $old -> $new (new skill(s): $($added -join ', '); restart session to refresh skill menus)."
} else {
    Write-Output "namek-stack: updated $old -> $new."
}
