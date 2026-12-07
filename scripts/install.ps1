<#
.SYNOPSIS
    Install or uninstall the MyAISetup skill for Antigravity, Claude Code, and/or .agents.

.DESCRIPTION
    Links (via directory junction by default) or copies skills\myaisetup into global
    or project-local skill directories. Safe on reruns: identical links are skipped,
    and existing differing destinations require -Force to replace.
#>
[CmdletBinding()]
param(
    [string[]]$Targets = @('all'),
    [string]$Project = '',
    [switch]$Copy,
    [switch]$Force,
    [switch]$Uninstall,
    [switch]$DryRun,
    [switch]$Help
)

$ErrorActionPreference = 'Stop'

function Show-Usage {
    @"
Usage:
  .\scripts\install.ps1 [-Targets <all|antigravity|claude|agents>...] [-Project <dir>] [-Copy] [-Force] [-Uninstall] [-DryRun] [-Help]

Options:
  -Targets <list>   Target tools: all (default), antigravity, claude, agents.
                    Accepts comma-separated values or a PowerShell array.
  -Project <dir>    Install into a specific project directory instead of `$HOME.
  -Copy             Copy files instead of creating a directory junction.
  -Force            Replace existing destinations that differ from the source.
  -Uninstall        Remove installed myaisetup skill from the selected targets.
  -DryRun           Show planned actions without modifying the filesystem.
  -Help             Show this help message and exit.

Target paths:
  Global (default):
    antigravity  -> `$HOME\.gemini\config\skills\myaisetup
    claude       -> `$HOME\.claude\skills\myaisetup
    agents       -> `$HOME\.agents\skills\myaisetup

  Project-local (-Project <dir>):
    antigravity  -> <dir>\.agents\skills\myaisetup
    claude       -> <dir>\.claude\skills\myaisetup
    agents       -> <dir>\.agents\skills\myaisetup

Examples:
  .\scripts\install.ps1
  .\scripts\install.ps1 -Targets antigravity,claude
  .\scripts\install.ps1 -Project C:\code\my-app -Targets antigravity
  .\scripts\install.ps1 -Copy -Force
  .\scripts\install.ps1 -Uninstall
"@ | Write-Output
}

function Test-IsReparsePoint {
    param([Parameter(Mandatory = $true)][string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) {
        return $false
    }
    $item = Get-Item -LiteralPath $Path -Force
    return [bool]($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint)
}

function Get-LinkTargetNormalized {
    param([Parameter(Mandatory = $true)][string]$Path)
    if (-not (Test-IsReparsePoint -Path $Path)) {
        return $null
    }
    $item = Get-Item -LiteralPath $Path -Force
    $rawTarget = $item.Target
    if ($null -eq $rawTarget) {
        return $null
    }
    if ($rawTarget -is [System.Array]) {
        if ($rawTarget.Count -eq 0) {
            return $null
        }
        $rawTarget = [string]$rawTarget[0]
    } else {
        $rawTarget = [string]$rawTarget
    }
    if ([string]::IsNullOrWhiteSpace($rawTarget)) {
        return $null
    }
    if (-not [System.IO.Path]::IsPathRooted($rawTarget)) {
        $parentDir = Split-Path -Parent $Path
        $rawTarget = Join-Path $parentDir $rawTarget
    }
    try {
        return [System.IO.Path]::GetFullPath($rawTarget).TrimEnd('\')
    } catch {
        return $rawTarget.TrimEnd('\')
    }
}

function Remove-ExistingTarget {
    param([Parameter(Mandatory = $true)][string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) {
        return
    }
    $item = Get-Item -LiteralPath $Path -Force
    if ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
        # Remove only the junction/symlink itself; never recurse into target contents.
        if ($item.Attributes -band [System.IO.FileAttributes]::Directory) {
            [System.IO.Directory]::Delete($Path)
        } else {
            [System.IO.File]::Delete($Path)
        }
        return
    }
    if ($item.PSIsContainer) {
        Remove-Item -LiteralPath $Path -Recurse -Force
    } else {
        Remove-Item -LiteralPath $Path -Force
    }
}

if ($Help) {
    Show-Usage
    exit 0
}

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RepoRoot = Split-Path -Parent $ScriptDir
$SourceDir = [System.IO.Path]::GetFullPath((Join-Path $RepoRoot 'skills\myaisetup')).TrimEnd('\')
$SkillFile = Join-Path $SourceDir 'SKILL.md'

if (-not (Test-Path -LiteralPath $SourceDir -PathType Container) -or -not (Test-Path -LiteralPath $SkillFile -PathType Leaf)) {
    Write-Error "Skill source directory not found or missing SKILL.md: $SourceDir"
    exit 1
}

$expandedTargets = New-Object System.Collections.Generic.List[string]
foreach ($entry in $Targets) {
    foreach ($part in ($entry -split ',')) {
        $token = $part.Trim().ToLowerInvariant()
        if ([string]::IsNullOrEmpty($token)) {
            continue
        }
        switch ($token) {
            'all' {
                $expandedTargets.Add('antigravity')
                $expandedTargets.Add('claude')
                $expandedTargets.Add('agents')
            }
            'antigravity' { $expandedTargets.Add('antigravity') }
            'claude'      { $expandedTargets.Add('claude') }
            'agents'      { $expandedTargets.Add('agents') }
            default {
                Write-Error "Unknown target '$part'. Valid targets: all, antigravity, claude, agents."
                exit 1
            }
        }
    }
}

if ($expandedTargets.Count -eq 0) {
    Write-Error 'No valid targets specified. Valid targets: all, antigravity, claude, agents.'
    exit 1
}

$BaseProjectDir = ''
if (-not [string]::IsNullOrWhiteSpace($Project)) {
    if (-not (Test-Path -LiteralPath $Project -PathType Container)) {
        Write-Error "Project directory does not exist: $Project"
        exit 1
    }
    $BaseProjectDir = (Resolve-Path -LiteralPath $Project).Path.TrimEnd('\')
}

$destinations = New-Object System.Collections.Generic.List[string]
$seenPaths = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)

foreach ($targetName in $expandedTargets) {
    if ($BaseProjectDir) {
        switch ($targetName) {
            'antigravity' { $dest = Join-Path $BaseProjectDir '.agents\skills\myaisetup' }
            'claude'      { $dest = Join-Path $BaseProjectDir '.claude\skills\myaisetup' }
            'agents'      { $dest = Join-Path $BaseProjectDir '.agents\skills\myaisetup' }
        }
    } else {
        switch ($targetName) {
            'antigravity' { $dest = Join-Path $HOME '.gemini\config\skills\myaisetup' }
            'claude'      { $dest = Join-Path $HOME '.claude\skills\myaisetup' }
            'agents'      { $dest = Join-Path $HOME '.agents\skills\myaisetup' }
        }
    }
    $normalizedDest = [System.IO.Path]::GetFullPath($dest).TrimEnd('\')
    if ($seenPaths.Add($normalizedDest)) {
        $destinations.Add($normalizedDest)
    }
}

$hadSkipped = $false
$installedAny = $false

foreach ($dest in $destinations) {
    if ($Uninstall) {
        if (-not (Test-Path -LiteralPath $dest)) {
            Write-Output "not installed: $dest"
            continue
        }
        if ($DryRun) {
            Write-Output "[dry-run] would remove: $dest"
            continue
        }
        Remove-ExistingTarget -Path $dest
        Write-Output "removed: $dest"
        continue
    }

    $exists = Test-Path -LiteralPath $dest
    if ($exists) {
        if (-not $Copy -and (Test-IsReparsePoint -Path $dest)) {
            $currentTarget = Get-LinkTargetNormalized -Path $dest
            if ($currentTarget -and ($currentTarget -ieq $SourceDir)) {
                Write-Output "already linked: $dest -> $SourceDir"
                $installedAny = $true
                continue
            }
        }

        if (-not $Force) {
            Write-Warning "skipped (already exists; re-run with -Force to replace): $dest"
            $hadSkipped = $true
            continue
        }

        if ($DryRun) {
            Write-Output "[dry-run] would replace: $dest"
        } else {
            Remove-ExistingTarget -Path $dest
        }
    }

    $parentDir = Split-Path -Parent $dest
    if ($DryRun) {
        if ($Copy) {
            Write-Output "[dry-run] would copy: $SourceDir -> $dest"
        } else {
            Write-Output "[dry-run] would link: $dest -> $SourceDir"
        }
        continue
    }

    if (-not (Test-Path -LiteralPath $parentDir -PathType Container)) {
        New-Item -ItemType Directory -Path $parentDir -Force | Out-Null
    }

    if ($Copy) {
        Copy-Item -LiteralPath $SourceDir -Destination $dest -Recurse -Force
        Write-Output "copied: $SourceDir -> $dest"
        $installedAny = $true
    } else {
        New-Item -ItemType Junction -Path $dest -Target $SourceDir | Out-Null
        Write-Output "linked: $dest -> $SourceDir"
        $installedAny = $true
    }
}

if (-not $Uninstall -and -not $DryRun -and $installedAny) {
    Write-Output ''
    Write-Output 'Next: start a new agent session in your target project and tell the agent: "Run the myaisetup skill to configure this project."'
}

if ($hadSkipped) {
    Write-Output 'Some destinations were skipped because they already exist. Re-run with -Force to replace them.'
}
