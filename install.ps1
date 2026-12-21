<#
.SYNOPSIS
    Additively links this git repository under the "Namek-ai-stack" namespace without copying or
    overwriting any existing skills, folders, symlinks, or junctions.

.DESCRIPTION
    Creates strictly additive NTFS directory junctions (no admin rights required):
      - %USERPROFILE%\.agents\skills\Namek-ai-stack  -> <repo>\.agents\skills   (Codex & universal hub)
      - %USERPROFILE%\.claude\skills\Namek-ai-stack  -> <repo>                  (Claude Code @skills-dir plugin, if ~/.claude exists or -ClaudeConfigDir is set)
    And additively appends { "path": "~/.agents/skills/Namek-ai-stack" } to:
      - %USERPROFILE%\.gemini\config\skills.json                                (Antigravity / T3 Code)

    Safety guarantees:
      - Never overwrites or deletes existing files, folders, symlinks, or junctions.
      - Never writes inside a parent skills directory that is itself a symlink/junction to another location.
      - Adding or editing skills inside this git repo takes effect automatically without re-running this script.

.EXAMPLE
    .\install.ps1
.EXAMPLE
    .\install.ps1 -ClaudeConfigDir "$env:USERPROFILE\.claude_personal"
.EXAMPLE
    .\install.ps1 -Uninstall
#>
[CmdletBinding()]
param(
    [string]$ClaudeConfigDir,
    [switch]$SkipAntigravity,
    [switch]$SkipClaude,
    [switch]$Uninstall
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$StackName = 'Namek-ai-stack'
$HubManifestPath = "~/.agents/skills/$StackName"

function Normalize-FsPath {
    param([string]$Path)
    if ([string]::IsNullOrWhiteSpace($Path)) { return '' }
    $clean = $Path -replace '^\\\\\?\\', ''
    try {
        $clean = [System.IO.Path]::GetFullPath($clean)
    } catch {
        # Preserve cleaned string if path cannot be resolved
    }
    return $clean.TrimEnd('\', '/')
}

function Resolve-PowerShellFsPath {
    param([string]$Path)
    if ([string]::IsNullOrWhiteSpace($Path)) { return '' }
    $provider = $null
    $drive = $null
    $resolved = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Path, [ref]$provider, [ref]$drive)
    if ($null -eq $provider -or $provider.Name -ne 'FileSystem') {
        $providerName = if ($null -ne $provider) { $provider.Name } else { 'unknown' }
        throw "Path '$Path' must resolve to a FileSystem location (got provider '$providerName')."
    }
    if ($resolved.Length -gt 3) {
        $resolved = $resolved.TrimEnd('\', '/')
    }
    return $resolved
}

function Test-IsReparsePoint {
    param([string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) { return $false }
    $item = Get-Item -LiteralPath $Path -Force
    return $item.Attributes.HasFlag([System.IO.FileAttributes]::ReparsePoint)
}

function Get-LinkTargetPath {
    param([System.IO.FileSystemInfo]$Item)
    if (-not $Item.Attributes.HasFlag([System.IO.FileAttributes]::ReparsePoint)) {
        return $null
    }
    $targetProp = $Item.PSObject.Properties['Target']
    if ($null -eq $targetProp -or $null -eq $targetProp.Value) {
        return $null
    }
    $raw = @($targetProp.Value)[0]
    if ([string]::IsNullOrWhiteSpace($raw)) { return $null }
    return (Normalize-FsPath $raw)
}

function Remove-JunctionSafely {
    param([string]$Path)
    if ([string]::IsNullOrWhiteSpace($Path) -or -not ($Path -match '^([A-Za-z]:\\|\\\\)')) {
        throw "Refusing to delete junction via non-absolute path: '$Path'"
    }
    # RemoveDirectoryW deletes only the junction reparse point and never touches target contents.
    [System.IO.Directory]::Delete($Path, $false)
}

function Ensure-SafeRealParentDir {
    param(
        [string]$BaseDir,
        [string]$SkillsDir,
        [switch]$CreateIfMissing
    )

    foreach ($dirToCheck in @($BaseDir, $SkillsDir)) {
        if (Test-IsReparsePoint -Path $dirToCheck) {
            $item = Get-Item -LiteralPath $dirToCheck -Force
            $target = Get-LinkTargetPath -Item $item
            Write-Warning "Skipping ${SkillsDir}: $dirToCheck is itself a symlink/junction (target: $target). Refusing to write inside another linked directory. Convert it to a real folder containing per-stack links to combine multiple stacks."
            return $false
        }
    }

    if (-not (Test-Path -LiteralPath $SkillsDir)) {
        if ($CreateIfMissing) {
            New-Item -ItemType Directory -Force -Path $SkillsDir | Out-Null
        } else {
            return $false
        }
    }

    return $true
}

function Set-AdditiveStackLink {
    param(
        [string]$BaseDir,
        [string]$SkillsDir,
        [string]$LinkName,
        [string]$TargetPath,
        [switch]$UninstallMode
    )

    $resolvedBaseDir = Resolve-PowerShellFsPath -Path $BaseDir
    $resolvedSkillsDir = Resolve-PowerShellFsPath -Path $SkillsDir
    $normalizedTarget = Normalize-FsPath $TargetPath
    $linkPath = Join-Path $resolvedSkillsDir $LinkName

    if ($UninstallMode) {
        if (-not (Ensure-SafeRealParentDir -BaseDir $resolvedBaseDir -SkillsDir $resolvedSkillsDir)) {
            if (-not (Test-Path -LiteralPath $resolvedSkillsDir)) {
                Write-Host "  [skip]    $linkPath (parent directory does not exist)"
            }
            return $false
        }

        if (-not (Test-Path -LiteralPath $linkPath)) {
            Write-Host "  [skip]    $linkPath (not present)"
            return $true
        }

        $existing = Get-Item -LiteralPath $linkPath -Force
        $currentTarget = Get-LinkTargetPath -Item $existing
        if ($null -ne $currentTarget -and $currentTarget.Equals($normalizedTarget, [System.StringComparison]::OrdinalIgnoreCase)) {
            Remove-JunctionSafely -Path $existing.FullName
            Write-Host "  [removed] $($existing.FullName)"
            return $true
        }

        Write-Warning "Leaving $($existing.FullName) untouched (it does not link to $normalizedTarget)."
        return $false
    }

    if (-not (Ensure-SafeRealParentDir -BaseDir $resolvedBaseDir -SkillsDir $resolvedSkillsDir -CreateIfMissing)) {
        return $false
    }

    if (Test-Path -LiteralPath $linkPath) {
        $existing = Get-Item -LiteralPath $linkPath -Force
        $currentTarget = Get-LinkTargetPath -Item $existing

        if ($null -ne $currentTarget -and $currentTarget.Equals($normalizedTarget, [System.StringComparison]::OrdinalIgnoreCase)) {
            Write-Host "  [ok]      $($existing.FullName) -> $normalizedTarget"
            return $true
        }

        $kind = if ($null -ne $currentTarget) { "symlink/junction to $currentTarget" } else { "existing file or folder" }
        Write-Warning "Skipping $($existing.FullName): already exists as $kind. Refusing to overwrite."
        return $false
    }

    New-Item -ItemType Junction -Path $linkPath -Target $normalizedTarget | Out-Null
    Write-Host "  [linked]  $linkPath -> $normalizedTarget"
    return $true
}

function Read-Utf8TextStrict {
    param([string]$Path)
    $bytes = [System.IO.File]::ReadAllBytes($Path)
    $utf8Strict = New-Object System.Text.UTF8Encoding($false, $true)
    if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
        return $utf8Strict.GetString($bytes, 3, $bytes.Length - 3)
    }
    return $utf8Strict.GetString($bytes)
}

function Update-AntigravitySkillsManifest {
    param(
        [string]$GeminiConfigDir,
        [string]$EntryPath,
        [switch]$UninstallMode
    )

    $manifestPath = Join-Path $GeminiConfigDir 'skills.json'
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)

    if (-not (Test-Path -LiteralPath $manifestPath)) {
        if ($UninstallMode) {
            Write-Host "  [skip]    $manifestPath (does not exist)"
            return
        }

        if (-not (Test-Path -LiteralPath $GeminiConfigDir)) {
            New-Item -ItemType Directory -Force -Path $GeminiConfigDir | Out-Null
        }

        $manifest = [ordered]@{
            entries = @(
                [ordered]@{ path = $EntryPath }
            )
        }
        $json = $manifest | ConvertTo-Json -Depth 100
        [System.IO.File]::WriteAllText($manifestPath, "$json`n", $utf8NoBom)
        Write-Host "  [created] $manifestPath (added `"$EntryPath`")"
        return
    }

    try {
        $rawContent = Read-Utf8TextStrict -Path $manifestPath
    } catch {
        if ($UninstallMode) {
            Write-Warning "Leaving $manifestPath untouched (failed to read as valid UTF-8): $($_.Exception.Message)"
        } else {
            Write-Warning "Skipping ${manifestPath}: failed to read existing file as valid UTF-8 ($($_.Exception.Message)). Refusing to overwrite; add `"$EntryPath`" manually."
        }
        return
    }

    if ([string]::IsNullOrWhiteSpace($rawContent)) {
        if ($UninstallMode) {
            Write-Host "  [skip]    $manifestPath (empty)"
        } else {
            Write-Warning "Skipping ${manifestPath}: file already exists and is empty. Refusing to overwrite; add `"$EntryPath`" manually."
        }
        return
    }

    try {
        $parsed = $rawContent | ConvertFrom-Json
    } catch {
        if ($UninstallMode) {
            Write-Warning "Leaving $manifestPath untouched (failed to parse JSON): $($_.Exception.Message)"
        } else {
            Write-Warning "Skipping ${manifestPath}: failed to parse existing JSON ($($_.Exception.Message)). Refusing to overwrite; add `"$EntryPath`" manually."
        }
        return
    }

    if (-not $rawContent.TrimStart().StartsWith('{') -or $null -eq $parsed -or -not ($parsed -is [System.Management.Automation.PSCustomObject])) {
        if ($UninstallMode) {
            Write-Warning "Leaving $manifestPath untouched (expected a top-level JSON object)."
        } else {
            Write-Warning "Skipping ${manifestPath}: expected a top-level JSON object. Refusing to overwrite; add `"$EntryPath`" manually."
        }
        return
    }

    $entriesProp = $parsed.PSObject.Properties['entries']
    $entries = New-Object 'System.Collections.Generic.List[object]'
    if ($null -ne $entriesProp) {
        if (-not ($parsed.entries -is [System.Array])) {
            if ($UninstallMode) {
                Write-Warning "Leaving $manifestPath untouched (expected `"entries`" to be a JSON array)."
            } else {
                Write-Warning "Skipping ${manifestPath}: expected `"entries`" to be a JSON array. Refusing to overwrite; add `"$EntryPath`" manually."
            }
            return
        }

        foreach ($entry in $parsed.entries) {
            if (-not ($entry -is [System.Management.Automation.PSCustomObject])) {
                if ($UninstallMode) {
                    Write-Warning "Leaving $manifestPath untouched (expected every item in `"entries`" to be a JSON object)."
                } else {
                    Write-Warning "Skipping ${manifestPath}: expected every item in `"entries`" to be a JSON object. Refusing to overwrite; add `"$EntryPath`" manually."
                }
                return
            }
            $entries.Add($entry)
        }
    }

    if ($UninstallMode) {
        if ($null -eq $entriesProp) {
            Write-Host "  [skip]    $manifestPath (no entries)"
            return
        }

        $remaining = New-Object 'System.Collections.Generic.List[object]'
        $removedCount = 0
        foreach ($entry in $entries) {
            if ($null -ne $entry.PSObject.Properties['path'] -and $entry.path -is [string]) {
                $p = $entry.path.Replace('\', '/').TrimEnd('/')
                if ($p -eq $EntryPath) {
                    $removedCount++
                    continue
                }
            }
            $remaining.Add($entry)
        }

        if ($removedCount -eq 0) {
            Write-Host "  [skip]    $manifestPath does not list `"$EntryPath`""
            return
        }

        $parsed.entries = $remaining.ToArray()
        $json = $parsed | ConvertTo-Json -Depth 100
        [System.IO.File]::WriteAllText($manifestPath, "$json`n", $utf8NoBom)
        Write-Host "  [updated] $manifestPath (removed `"$EntryPath`", kept $($remaining.Count) other entry/entries)"
        return
    }

    foreach ($entry in $entries) {
        if ($null -ne $entry.PSObject.Properties['path'] -and $entry.path -is [string]) {
            $p = $entry.path.Replace('\', '/').TrimEnd('/')
            if ($p -eq $EntryPath) {
                Write-Host "  [ok]      $manifestPath already includes `"$EntryPath`""
                return
            }
        }
    }

    $entries.Add([PSCustomObject]@{ path = $EntryPath })
    if ($null -eq $entriesProp) {
        $parsed | Add-Member -MemberType NoteProperty -Name 'entries' -Value $entries.ToArray()
    } else {
        $parsed.entries = $entries.ToArray()
    }

    $json = $parsed | ConvertTo-Json -Depth 100
    [System.IO.File]::WriteAllText($manifestPath, "$json`n", $utf8NoBom)
    Write-Host "  [updated] $manifestPath (added `"$EntryPath`")"
}

$repoRoot = $PSScriptRoot
$repoSkillsRoot = Join-Path $repoRoot '.agents\skills'

if (-not (Test-Path -LiteralPath $repoSkillsRoot)) {
    throw "Skills directory not found at $repoSkillsRoot"
}

$actionLabel = if ($Uninstall) { 'Unlinking' } else { 'Linking' }
Write-Host "$actionLabel $StackName from $repoRoot (strictly additive, never overwrites)..."

# 1. Universal / Codex hub (~/.agents/skills/Namek-ai-stack -> <repo>/.agents/skills)
$agentsBaseDir = Join-Path $env:USERPROFILE '.agents'
$agentsSkillsDir = Join-Path $agentsBaseDir 'skills'
Write-Host "`n[Universal / Codex] $agentsSkillsDir\$StackName"
$agentsReady = Set-AdditiveStackLink `
    -BaseDir $agentsBaseDir `
    -SkillsDir $agentsSkillsDir `
    -LinkName $StackName `
    -TargetPath $repoSkillsRoot `
    -UninstallMode:$Uninstall

# 2. Claude Code (<CLAUDE_CONFIG_DIR>/skills/Namek-ai-stack -> <repo>, loaded as @skills-dir plugin via .claude-plugin/plugin.json)
if (-not $SkipClaude) {
    $claudeRoot = if (-not [string]::IsNullOrWhiteSpace($ClaudeConfigDir)) {
        Resolve-PowerShellFsPath -Path $ClaudeConfigDir
    } elseif (-not [string]::IsNullOrWhiteSpace($env:CLAUDE_CONFIG_DIR)) {
        Resolve-PowerShellFsPath -Path $env:CLAUDE_CONFIG_DIR
    } else {
        Resolve-PowerShellFsPath -Path (Join-Path $env:USERPROFILE '.claude')
    }

    if ((-not [string]::IsNullOrWhiteSpace($ClaudeConfigDir)) -or (Test-Path -LiteralPath $claudeRoot)) {
        $claudeSkillsDir = Join-Path $claudeRoot 'skills'
        Write-Host "`n[Claude Code] $claudeSkillsDir\$StackName"
        $null = Set-AdditiveStackLink `
            -BaseDir $claudeRoot `
            -SkillsDir $claudeSkillsDir `
            -LinkName $StackName `
            -TargetPath $repoRoot `
            -UninstallMode:$Uninstall
    }
}

# 3. Antigravity (~/.gemini/config/skills.json += "~/.agents/skills/Namek-ai-stack")
if (-not $SkipAntigravity) {
    $geminiConfigDir = Join-Path $env:USERPROFILE '.gemini\config'
    Write-Host "`n[Antigravity] $geminiConfigDir\skills.json"
    if ($Uninstall -or $agentsReady) {
        Update-AntigravitySkillsManifest `
            -GeminiConfigDir $geminiConfigDir `
            -EntryPath $HubManifestPath `
            -UninstallMode:$Uninstall
    } else {
        Write-Warning "Skipping $geminiConfigDir\skills.json because $agentsSkillsDir\$StackName was not linked."
    }
}

Write-Host "`nDone. Restart your agent session (or open a new thread in T3 Code) to pick up changes."
