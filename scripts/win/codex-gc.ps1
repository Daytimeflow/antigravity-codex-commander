param(
    [ValidateRange(1, 365)]
    [int]$ImageDays = 7,

    [ValidateRange(1, 365)]
    [int]$SessionDays = 7,

    [ValidateRange(1, 365)]
    [int]$ScratchDays = 14,

    [switch]$IncludeScratch,

    # Safety default is DRY-RUN. Pass -Apply only to actually delete eligible codex_exec-owned cache files.
    [switch]$Apply
)

$ErrorActionPreference = "Stop"
$utf8NoBom = [System.Text.UTF8Encoding]::new($false)
[Console]::OutputEncoding = $utf8NoBom
$OutputEncoding = $utf8NoBom

$now = Get-Date
$codexHome = if (-not [string]::IsNullOrWhiteSpace($env:CODEX_HOME)) {
    $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($env:CODEX_HOME.Trim())
} else {
    Join-Path $env:USERPROFILE ".codex"
}
$agBrain = Join-Path $env:USERPROFILE ".gemini\antigravity\brain"
$ownedRegistryPath = Join-Path $codexHome ".codex-sol-owned-sessions.txt"

function Test-IsReparsePoint([System.IO.FileSystemInfo]$Item) {
    return (($Item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0)
}

# Verify NO segment along the entire path (from drive root down to target) is a reparse point / junction / symlink
function Test-PathHasNoReparseAncestors([string]$TargetPath) {
    if (-not $TargetPath) { return $false }
    $full = [System.IO.Path]::GetFullPath($TargetPath).TrimEnd('\')
    $root = [System.IO.Path]::GetPathRoot($full)
    if (-not $root) { return $false }
    $cur = $full
    while ($cur.Length -gt $root.Length) {
        if (Test-Path -LiteralPath $cur) {
            try {
                $item = Get-Item -LiteralPath $cur -Force -ErrorAction Stop
                if (Test-IsReparsePoint $item) { return $false }
            } catch {
                return $false
            }
        }
        $parent = [System.IO.Path]::GetDirectoryName($cur)
        if (-not $parent -or $parent -eq $cur) { break }
        $cur = $parent
    }
    return $true
}

function Safe-DeleteFile([string]$FilePath, [string]$CanonicalRoot) {
    $full = [System.IO.Path]::GetFullPath($FilePath)
    if (-not $full.StartsWith($CanonicalRoot, [System.StringComparison]::OrdinalIgnoreCase)) { return $false }
    if (-not (Test-PathHasNoReparseAncestors $full)) { return $false }
    [System.IO.File]::Delete($full)
    return $true
}

function Get-SafeFiles([string]$RootPath, [string]$Filter = "*") {
    $results = [System.Collections.Generic.List[System.IO.FileInfo]]::new()
    if (-not (Test-Path -LiteralPath $RootPath -PathType Container)) { return $results }
    if (-not (Test-PathHasNoReparseAncestors $RootPath)) {
        [Console]::Error.WriteLine("[codex-gc] WARNING: Skipping root containing reparse point / junction: $RootPath")
        return $results
    }
    $rootItem = Get-Item -LiteralPath $RootPath -Force
    $canonicalRoot = [System.IO.Path]::GetFullPath($rootItem.FullName).TrimEnd('\') + '\'
    $queue = [System.Collections.Generic.Queue[string]]::new()
    $queue.Enqueue($rootItem.FullName)

    while ($queue.Count -gt 0) {
        $dir = $queue.Dequeue()
        $entries = $null
        try { $entries = [System.IO.DirectoryInfo]::new($dir).EnumerateFileSystemInfos() } catch { continue }
        foreach ($entry in $entries) {
            if (Test-IsReparsePoint $entry) { continue }
            $full = [System.IO.Path]::GetFullPath($entry.FullName)
            if (-not $full.StartsWith($canonicalRoot, [System.StringComparison]::OrdinalIgnoreCase)) { continue }
            if ($entry -is [System.IO.DirectoryInfo]) {
                $queue.Enqueue($entry.FullName)
            } elseif ($entry -is [System.IO.FileInfo]) {
                if ($Filter -eq "*" -or $entry.Name -like $Filter) { $results.Add($entry) }
            }
        }
    }
    return $results
}

function Remove-EmptySubdirs([string]$RootPath) {
    if (-not (Test-Path -LiteralPath $RootPath -PathType Container)) { return 0 }
    if (-not (Test-PathHasNoReparseAncestors $RootPath)) { return 0 }
    $canonicalRoot = [System.IO.Path]::GetFullPath($RootPath).TrimEnd('\') + '\'
    $removed = 0
    $dirs = Get-ChildItem -LiteralPath $RootPath -Directory -Recurse -ErrorAction SilentlyContinue |
        Where-Object { -not (Test-IsReparsePoint $_) } |
        Sort-Object { $_.FullName.Length } -Descending

    foreach ($d in $dirs) {
        $full = [System.IO.Path]::GetFullPath($d.FullName)
        if (-not $full.StartsWith($canonicalRoot, [System.StringComparison]::OrdinalIgnoreCase)) { continue }
        if (-not (Test-PathHasNoReparseAncestors $full)) { continue }
        try {
            $hasAny = [System.IO.Directory]::EnumerateFileSystemEntries($d.FullName).GetEnumerator().MoveNext()
            if (-not $hasAny) {
                [System.IO.Directory]::Delete($d.FullName, $false)
                $removed++
            }
        } catch {}
    }
    return $removed
}

function Get-SessionMeta([string]$JsonlPath) {
    try {
        $reader = [System.IO.StreamReader]::new($JsonlPath, $utf8NoBom)
        try { $line1 = $reader.ReadLine() } finally { $reader.Dispose() }
        if (-not $line1) { return $null }
        $obj = $line1 | ConvertFrom-Json
        if ($null -eq $obj.payload) { return $null }
        return [pscustomobject]@{
            Id         = if ($obj.payload.id) { ([string]$obj.payload.id).ToLowerInvariant() } else { "" }
            Originator = if ($obj.payload.originator) { [string]$obj.payload.originator } else { "" }
            Source     = if ($obj.payload.source -is [string]) { [string]$obj.payload.source } else { "" }
        }
    } catch {
        return $null
    }
}

function Extract-UuidFromFilename([string]$FileName) {
    if ($FileName -match '([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12})\.jsonl$') {
        return $Matches[1].ToLowerInvariant()
    }
    return ""
}

function Persist-OwnedUuid([string]$Uuid) {
    if (-not $Uuid) { return $false }
    if (-not (Test-PathHasNoReparseAncestors $ownedRegistryPath)) { return $false }
    $mutex = $null
    $acquired = $false
    try {
        $mutex = [System.Threading.Mutex]::new($false, "Local\CodexSolOwnedSessionsMutex")
        try { $acquired = $mutex.WaitOne(5000) }
        catch [System.Threading.AbandonedMutexException] { $acquired = $true }
        if (-not $acquired) { return $false }
        if ((Test-Path -LiteralPath $ownedRegistryPath) -and (Test-IsReparsePoint (Get-Item -LiteralPath $ownedRegistryPath -Force))) {
            return $false
        }
        [System.IO.File]::AppendAllText($ownedRegistryPath, "$Uuid`n", $utf8NoBom)
        return $true
    } catch {
        return $false
    } finally {
        if ($acquired -and $mutex) { try { $mutex.ReleaseMutex() } catch {} }
        if ($mutex) { $mutex.Dispose() }
    }
}

# Build strict ownership sets:
# ONLY sessions proven to be codex_exec (originator=='codex_exec' && source=='exec') or explicitly recorded by codex-sol
# are eligible for GC. Codex Desktop (active or archived) and unknown sessions are ALWAYS 100% protected.
$execOwnedIds = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
$registeredIds = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
$desktopProtectedIds = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)

if ((Test-Path -LiteralPath $ownedRegistryPath -PathType Leaf) -and (Test-PathHasNoReparseAncestors $ownedRegistryPath)) {
    Get-Content -LiteralPath $ownedRegistryPath -ErrorAction SilentlyContinue | ForEach-Object {
        $t = $_.Trim().ToLowerInvariant()
        if ($t -match '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$') {
            $null = $execOwnedIds.Add($t)
            $null = $registeredIds.Add($t)
        }
    }
}

# Scan archived_sessions first so archived Desktop or unreadable sessions are explicitly protected
$archivedRoot = Join-Path $codexHome "archived_sessions"
foreach ($af in (Get-SafeFiles -RootPath $archivedRoot -Filter "*.jsonl")) {
    $m = Get-SessionMeta $af.FullName
    $fid = if ($m -and $m.Id) { $m.Id } else { Extract-UuidFromFilename $af.Name }
    if ($fid -and (-not $m -or $m.Originator -ne "codex_exec" -or $m.Source -ne "exec")) {
        $null = $desktopProtectedIds.Add($fid)
    }
}

# Pass 1: Classify ALL session files before deciding deletions (ensures Desktop/unreadable UUID veto applies to sessions too)
$sessionsRoot = Join-Path $codexHome "sessions"
$sessionCutoff = $now.AddDays(-$SessionDays)
$allSessionFiles = Get-SafeFiles -RootPath $sessionsRoot -Filter "*.jsonl"

$classifiedSessions = [System.Collections.Generic.List[object]]::new()
foreach ($sf in $allSessionFiles) {
    $m = Get-SessionMeta $sf.FullName
    $fid = if ($m -and $m.Id) { $m.Id } else { Extract-UuidFromFilename $sf.Name }
    $isExec = ($null -ne $m) -and ($m.Originator -eq "codex_exec") -and ($m.Source -eq "exec")
    if ($isExec) {
        if ($fid) { $null = $execOwnedIds.Add($fid) }
    } else {
        if ($fid) { $null = $desktopProtectedIds.Add($fid) }
    }
    $classifiedSessions.Add([pscustomobject]@{
        File   = $sf
        Id     = $fid
        IsExec = $isExec
    })
}

# Apply Desktop/unknown veto across BOTH session and image ownership
foreach ($did in $desktopProtectedIds) {
    $null = $execOwnedIds.Remove($did)
}

$execSessionCount = 0; $execSessionBytes = 0L
$desktopSessionCount = 0; $desktopSessionBytes = 0L
$eligSessionItems = [System.Collections.Generic.List[object]]::new()

foreach ($item in $classifiedSessions) {
    $vetoed = ($item.Id -and $desktopProtectedIds.Contains($item.Id))
    if ($item.IsExec -and (-not $vetoed)) {
        $execSessionCount++
        $execSessionBytes += $item.File.Length
        if ($item.File.LastWriteTime -lt $sessionCutoff) {
            $eligSessionItems.Add($item)
        }
    } else {
        $desktopSessionCount++
        $desktopSessionBytes += $item.File.Length
    }
}

$imagesRoot = Join-Path $codexHome "generated_images"
$sessDelCount = 0; $sessDelBytes = 0L; $sessLocked = 0; $sessDirsTrim = 0
$eligSessionBytes = ($eligSessionItems | ForEach-Object { $_.File } | Measure-Object Length -Sum).Sum
if ($null -eq $eligSessionBytes) { $eligSessionBytes = 0L }

if ($Apply -and $eligSessionItems.Count -gt 0 -and (Test-PathHasNoReparseAncestors $sessionsRoot)) {
    $canonSess = [System.IO.Path]::GetFullPath($sessionsRoot).TrimEnd('\') + '\'
    foreach ($item in $eligSessionItems) {
        # Preserve image ownership proof BEFORE deleting session if its generated_images\<uuid> folder still exists
        if ($item.Id -and (-not $registeredIds.Contains($item.Id))) {
            $imgDir = Join-Path $imagesRoot $item.Id
            if (Test-Path -LiteralPath $imgDir -PathType Container) {
                $persisted = Persist-OwnedUuid $item.Id
                if (-not $persisted) {
                    $sessLocked++
                    continue
                }
                $null = $registeredIds.Add($item.Id)
            }
        }
        try {
            if (Safe-DeleteFile -FilePath $item.File.FullName -CanonicalRoot $canonSess) {
                $sessDelCount++
                $sessDelBytes += $item.File.Length
            }
        } catch {
            $sessLocked++
        }
    }
    $sessDirsTrim = Remove-EmptySubdirs -RootPath $sessionsRoot
}

# Target 2: generated_images — STRICTLY directories whose <uuid> is PROVEN codex_exec-owned
$imageCutoff = $now.AddDays(-$ImageDays)
$execImgCount = 0; $execImgBytes = 0L
$protectedImgCount = 0; $protectedImgBytes = 0L
$eligImgFiles = [System.Collections.Generic.List[System.IO.FileInfo]]::new()

if ((Test-Path -LiteralPath $imagesRoot -PathType Container) -and (Test-PathHasNoReparseAncestors $imagesRoot)) {
    $imgSubdirs = Get-ChildItem -LiteralPath $imagesRoot -Directory -ErrorAction SilentlyContinue |
        Where-Object { -not (Test-IsReparsePoint $_) }
    foreach ($d in $imgSubdirs) {
        $uuid = $d.Name.ToLowerInvariant()
        $files = Get-SafeFiles -RootPath $d.FullName -Filter "*"
        $isProvenExec = $execOwnedIds.Contains($uuid) -and (-not $desktopProtectedIds.Contains($uuid))
        foreach ($f in $files) {
            if ($isProvenExec) {
                $execImgCount++
                $execImgBytes += $f.Length
                if ($f.LastWriteTime -lt $imageCutoff) {
                    $eligImgFiles.Add($f)
                }
            } else {
                $protectedImgCount++
                $protectedImgBytes += $f.Length
            }
        }
    }
}

$imgDelCount = 0; $imgDelBytes = 0L; $imgLocked = 0; $imgDirsTrim = 0
$eligImgBytes = ($eligImgFiles | Measure-Object Length -Sum).Sum
if ($null -eq $eligImgBytes) { $eligImgBytes = 0L }

if ($Apply -and $eligImgFiles.Count -gt 0 -and (Test-PathHasNoReparseAncestors $imagesRoot)) {
    $canonImg = [System.IO.Path]::GetFullPath($imagesRoot).TrimEnd('\') + '\'
    $touchedExecImgDirs = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($f in $eligImgFiles) {
        try {
            if (Safe-DeleteFile -FilePath $f.FullName -CanonicalRoot $canonImg) {
                $imgDelCount++
                $imgDelBytes += $f.Length
                $parentDir = [System.IO.Path]::GetDirectoryName($f.FullName)
                if ($parentDir) { $null = $touchedExecImgDirs.Add($parentDir) }
            }
        } catch {
            $imgLocked++
        }
    }
    # Prune ONLY empty directories inside touched exec-owned UUID folders (NEVER touch Desktop or unproven UUID folders)
    foreach ($td in $touchedExecImgDirs) {
        $imgDirsTrim += (Remove-EmptySubdirs -RootPath $td)
        if ((Test-Path -LiteralPath $td -PathType Container) -and (Test-PathHasNoReparseAncestors $td)) {
            $fullTd = [System.IO.Path]::GetFullPath($td)
            if ($fullTd.StartsWith($canonImg, [System.StringComparison]::OrdinalIgnoreCase)) {
                try {
                    $hasAny = [System.IO.Directory]::EnumerateFileSystemEntries($fullTd).GetEnumerator().MoveNext()
                    if (-not $hasAny) {
                        [System.IO.Directory]::Delete($fullTd, $false)
                        $imgDirsTrim++
                    }
                } catch {}
            }
        }
    }
}

$summary = [System.Collections.Generic.List[object]]::new()
$summary.Add([pscustomobject]@{
    Target           = "codex_exec_sessions"
    RetentionDays    = $SessionDays
    ExecOwnedFiles   = $execSessionCount
    ExecOwnedMB      = [math]::Round($execSessionBytes / 1MB, 2)
    ProtectedFiles   = $desktopSessionCount
    ProtectedMB      = [math]::Round($desktopSessionBytes / 1MB, 2)
    EligibleFiles    = $eligSessionItems.Count
    EligibleMB       = [math]::Round($eligSessionBytes / 1MB, 2)
    DeletedFiles     = $sessDelCount
    ReclaimedMB      = [math]::Round($sessDelBytes / 1MB, 2)
    SkippedLocked    = $sessLocked
})
$summary.Add([pscustomobject]@{
    Target           = "codex_exec_images"
    RetentionDays    = $ImageDays
    ExecOwnedFiles   = $execImgCount
    ExecOwnedMB      = [math]::Round($execImgBytes / 1MB, 2)
    ProtectedFiles   = $protectedImgCount
    ProtectedMB      = [math]::Round($protectedImgBytes / 1MB, 2)
    EligibleFiles    = $eligImgFiles.Count
    EligibleMB       = [math]::Round($eligImgBytes / 1MB, 2)
    DeletedFiles     = $imgDelCount
    ReclaimedMB      = [math]::Round($imgDelBytes / 1MB, 2)
    SkippedLocked    = $imgLocked
})

# Target 3 (Optional): Antigravity scratch\sol-tasks ONLY (strictly .md/.txt/.json/.tmp brief/handoff files)
if ($IncludeScratch -and (Test-Path -LiteralPath $agBrain -PathType Container) -and (Test-PathHasNoReparseAncestors $agBrain)) {
    $scratchCutoff = $now.AddDays(-$ScratchDays)
    $sCount = 0; $sBytes = 0L; $sElig = [System.Collections.Generic.List[System.IO.FileInfo]]::new()
    $sDel = 0; $sDelBytes = 0L; $sLocked = 0
    $allowedScratchExts = @(".md", ".txt", ".json", ".log", ".tmp")

    $solTaskDirs = Get-ChildItem -LiteralPath $agBrain -Directory -ErrorAction SilentlyContinue |
        Where-Object { -not (Test-IsReparsePoint $_) } |
        ForEach-Object { Join-Path $_.FullName "scratch\sol-tasks" } |
        Where-Object { (Test-Path -LiteralPath $_ -PathType Container) -and (Test-PathHasNoReparseAncestors $_) }

    foreach ($dir in $solTaskDirs) {
        $canon = [System.IO.Path]::GetFullPath($dir).TrimEnd('\') + '\'
        foreach ($f in (Get-SafeFiles -RootPath $dir -Filter "*")) {
            if ($f.Extension.ToLowerInvariant() -notin $allowedScratchExts) { continue }
            $sCount++
            $sBytes += $f.Length
            if ($f.LastWriteTime -lt $scratchCutoff) {
                $sElig.Add($f)
                if ($Apply) {
                    try {
                        if (Safe-DeleteFile -FilePath $f.FullName -CanonicalRoot $canon) {
                            $sDel++; $sDelBytes += $f.Length
                        }
                    } catch { $sLocked++ }
                }
            }
        }
        if ($Apply) { $null = Remove-EmptySubdirs -RootPath $dir }
    }
    $sEligBytes = ($sElig | Measure-Object Length -Sum).Sum
    if ($null -eq $sEligBytes) { $sEligBytes = 0L }

    $summary.Add([pscustomobject]@{
        Target           = "agy_scratch_sol_tasks"
        RetentionDays    = $ScratchDays
        ExecOwnedFiles   = $sCount
        ExecOwnedMB      = [math]::Round($sBytes / 1MB, 2)
        ProtectedFiles   = 0
        ProtectedMB      = 0.00
        EligibleFiles    = $sElig.Count
        EligibleMB       = [math]::Round($sEligBytes / 1MB, 2)
        DeletedFiles     = $sDel
        ReclaimedMB      = [math]::Round($sDelBytes / 1MB, 2)
        SkippedLocked    = $sLocked
    })
}

$mode = if ($Apply) { "APPLIED" } else { "DRY_RUN (no files deleted; pass -Apply to reclaim)" }
Write-Output "=== CODEX-GC REPORT (DESKTOP-PROTECTED) | MODE: $mode | $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') ==="
Write-Output "Codex Home: $codexHome"
$summary | Format-Table -AutoSize

$procs = @(Get-Process -Name "codex*" -ErrorAction SilentlyContinue)
$procMB = [math]::Round((($procs | Measure-Object WorkingSet64 -Sum).Sum) / 1MB, 1)
$driveC = Get-PSDrive C -ErrorAction SilentlyContinue
$freeC = if ($driveC) { [math]::Round($driveC.Free / 1GB, 2) } else { -1 }

Write-Output "Active codex* processes: $($procs.Count) (total ${procMB} MB, read-only snapshot; never auto-killed)"
Write-Output "C: free space: ${freeC} GB"
Write-Output "PROTECTION SCOPE: Codex Desktop sessions, archived_sessions, Desktop/unproven generated_images, project workspaces, auth.json, config.toml, skills, sqlite DBs, reparse points/junctions, and files newer than retention window are excluded."
