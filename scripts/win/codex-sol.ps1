param(
    [Parameter(Mandatory = $true)]
    [string]$PromptFile,

    [Parameter(Mandatory = $true)]
    [string]$WorkDir,

    [Parameter(Mandatory = $true)]
    [string]$OutputFile,

    [ValidateSet("low", "medium", "high", "xhigh", "max")]
    [string]$Effort = "medium",

    [ValidateSet("workspace-write", "read-only", "danger-full-access")]
    [string]$Sandbox = "workspace-write",

    [string]$Model = "gpt-6.2-sol",

    [string]$SessionId = "",

    # Supports PowerShell array OR semicolon-delimited string (for .cmd launcher compatibility)
    [string[]]$AddDir = @(),

    # Supports PowerShell array OR semicolon-delimited string (for .cmd launcher compatibility)
    [string[]]$Image = @(),

    # Total wall-clock safety cap in seconds (default 1800s = 30 min; pass 0 for unlimited long-running tasks)
    [int]$TimeoutSec = 1800,

    # Silent-hang / zombie detector: kill only if stdout+stderr produce ZERO output for this many seconds (default 600s = 10 min; pass 0 to disable)
    [int]$IdleTimeoutSec = 600,

    [switch]$Worktree,

    # Default is ephemeral (no bloated session JSONL saved). Pass -Persist only when multi-turn resume is expected.
    [switch]$Persist,

    # Kept for backwards compatibility with existing invocations (default is already ephemeral unless -Persist or -Worktree is set).
    [switch]$Ephemeral,

    [switch]$SkipGitCheck,

    [switch]$AllowSubagents
)

$ErrorActionPreference = "Stop"
$utf8NoBom = [System.Text.UTF8Encoding]::new($false)
[Console]::InputEncoding = $utf8NoBom
[Console]::OutputEncoding = $utf8NoBom
$OutputEncoding = $utf8NoBom

function Fail-Fast([string]$Message, [int]$Code = 1) {
    [Console]::Error.WriteLine("[codex-sol] ERROR: $Message")
    exit $Code
}

function Resolve-PSPath([string]$RawPath) {
    return $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($RawPath)
}

function Expand-PathList([string[]]$Items) {
    $list = [System.Collections.Generic.List[string]]::new()
    foreach ($item in $Items) {
        if (-not $item) { continue }
        foreach ($part in ($item -split ';')) {
            $trimmed = $part.Trim()
            if ($trimmed) {
                $list.Add((Resolve-PSPath $trimmed))
            }
        }
    }
    return $list.ToArray()
}

# Validate flag combinations upfront
if ($Persist -and $Ephemeral) {
    Fail-Fast "Cannot specify both -Persist and -Ephemeral."
}
if ($Worktree -and $Ephemeral) {
    Fail-Fast "--worktree cannot be combined with -Ephemeral (Codex CLI requires persisted sessions for worktrees)."
}
if ($SessionId) {
    if ($Worktree) {
        Fail-Fast "-Worktree cannot be combined with -SessionId (codex exec resume does not support --worktree; start a fresh session instead)."
    }
    if ($PSBoundParameters.ContainsKey('Sandbox')) {
        Fail-Fast "-Sandbox cannot be overridden on -SessionId resume (codex exec resume ignores sandbox overrides; start a fresh session when sandbox must change)."
    }
    if ($PSBoundParameters.ContainsKey('AddDir')) {
        Fail-Fast "-AddDir cannot be passed on -SessionId resume (codex exec resume does not accept --add-dir; start a fresh session instead)."
    }
}

# Normalize all paths against PowerShell's current location (avoids .NET CurrentDirectory drift)
$PromptFile = Resolve-PSPath $PromptFile
$WorkDir = Resolve-PSPath $WorkDir
$OutputFile = Resolve-PSPath $OutputFile
$AddDirResolved = Expand-PathList $AddDir
$ImageResolved = Expand-PathList $Image

if (-not (Test-Path -LiteralPath $PromptFile -PathType Leaf)) {
    Fail-Fast "PromptFile not found: $PromptFile"
}
if (-not (Test-Path -LiteralPath $WorkDir -PathType Container)) {
    Fail-Fast "WorkDir not found: $WorkDir"
}
foreach ($dir in $AddDirResolved) {
    if (-not (Test-Path -LiteralPath $dir -PathType Container)) {
        Fail-Fast "AddDir not found: $dir"
    }
}
foreach ($img in $ImageResolved) {
    if (-not (Test-Path -LiteralPath $img -PathType Leaf)) {
        Fail-Fast "Reference image not found: $img"
    }
}

if (Test-Path -LiteralPath $OutputFile -PathType Container) {
    Fail-Fast "OutputFile points to an existing directory, not a file: $OutputFile"
}
# Clear any stale handoff file before launch so a failed run can NEVER leave an old DONE behind
if (Test-Path -LiteralPath $OutputFile -PathType Leaf) {
    try { [System.IO.File]::Delete($OutputFile) } catch { Fail-Fast "Cannot clear stale OutputFile before launch: $OutputFile" }
}

$outParent = Split-Path -Parent $OutputFile
if ($outParent -and -not (Test-Path -LiteralPath $outParent)) {
    New-Item -ItemType Directory -Path $outParent -Force | Out-Null
}

# Resolve newest installed OpenAI.Codex bundled codex.exe first, fallback to PATH
$codexExe = $null
try {
    $pkg = Get-AppxPackage OpenAI.Codex -ErrorAction SilentlyContinue | Sort-Object Version -Descending | Select-Object -First 1
    if ($pkg) {
        $candidate = Join-Path $pkg.InstallLocation "app\resources\codex.exe"
        if (Test-Path -LiteralPath $candidate -PathType Leaf) {
            $codexExe = $candidate
        }
    }
} catch {}
if (-not $codexExe) {
    $cmd = Get-Command codex.exe -ErrorAction SilentlyContinue
    if ($cmd) {
        $codexExe = $cmd.Source
    }
}
if (-not $codexExe) {
    Fail-Fast "Could not locate codex.exe in OpenAI.Codex AppX package or PATH."
}

$devInstructions = if ($AllowSubagents) {
    "You are an execution worker reporting to an external commander. Follow the task brief strictly, stay within assigned file ownership, do not guess architectural changes outside scope, use non-interactive flags for all commands, and stop once DONE CRITERIA are satisfied."
} else {
    "You are a direct execution worker reporting to an external commander. Do not spawn subagents. Follow the task brief strictly, stay within assigned file ownership, use non-interactive flags for all commands, avoid infinite retry loops (max 2 attempts per failing approach, then stop and report BLOCKER), and stop once DONE CRITERIA are satisfied."
}

# Worktree automatically implies persisted session (Codex CLI forbids --worktree + --ephemeral)
$useEphemeral = (-not $SessionId) -and (-not $Persist) -and (-not $Worktree)

# Use a unique per-run temp output file so stale handoffs can NEVER be misread if this run fails
$tempOutputFile = "$OutputFile.$PID.$([Guid]::NewGuid().ToString('N').Substring(0,8)).tmp"

$argsList = [System.Collections.Generic.List[string]]::new()
$argsList.Add("exec")

if ($SessionId) {
    $argsList.Add("resume")
    $argsList.Add("-m")
    $argsList.Add($Model)
    $argsList.Add("-c")
    $argsList.Add("model_reasoning_effort=$Effort")
    $argsList.Add("-c")
    $argsList.Add("approval_policy=never")
    $argsList.Add("-c")
    $argsList.Add("developer_instructions=$devInstructions")
    if (-not $AllowSubagents) {
        $argsList.Add("--disable")
        $argsList.Add("multi_agent")
        $argsList.Add("--disable")
        $argsList.Add("multi_agent_v2")
        $argsList.Add("-c")
        $argsList.Add("agents.max_threads=1")
        $argsList.Add("-c")
        $argsList.Add("agents.max_depth=0")
    }
    foreach ($img in $ImageResolved) {
        $argsList.Add("-i")
        $argsList.Add($img)
    }
    if ($Ephemeral) { $argsList.Add("--ephemeral") }
    if ($SkipGitCheck) { $argsList.Add("--skip-git-repo-check") }
    $argsList.Add("-o")
    $argsList.Add($tempOutputFile)
    $argsList.Add($SessionId)
    $argsList.Add("-")
} else {
    $argsList.Add("-m")
    $argsList.Add($Model)
    $argsList.Add("-c")
    $argsList.Add("model_reasoning_effort=$Effort")
    $argsList.Add("-c")
    $argsList.Add("approval_policy=never")
    $argsList.Add("-c")
    $argsList.Add("developer_instructions=$devInstructions")
    if (-not $AllowSubagents) {
        $argsList.Add("--disable")
        $argsList.Add("multi_agent")
        $argsList.Add("--disable")
        $argsList.Add("multi_agent_v2")
        $argsList.Add("-c")
        $argsList.Add("agents.max_threads=1")
        $argsList.Add("-c")
        $argsList.Add("agents.max_depth=0")
    }
    $argsList.Add("-s")
    $argsList.Add($Sandbox)
    $argsList.Add("-C")
    $argsList.Add($WorkDir)
    foreach ($dir in $AddDirResolved) {
        $argsList.Add("--add-dir")
        $argsList.Add($dir)
    }
    foreach ($img in $ImageResolved) {
        $argsList.Add("-i")
        $argsList.Add($img)
    }
    if ($Worktree) { $argsList.Add("--worktree") }
    if ($useEphemeral) { $argsList.Add("--ephemeral") }
    if ($SkipGitCheck) { $argsList.Add("--skip-git-repo-check") }
    $argsList.Add("-o")
    $argsList.Add($tempOutputFile)
    $argsList.Add("-")
}

$promptText = [System.IO.File]::ReadAllText($PromptFile, $utf8NoBom)

# Compiled C# runner: starts stdout/stderr readers AND async stdin writer simultaneously from t=0,
# enforces hard timeout across the entire lifecycle (including stdin write), and captures exact session id.
if (-not ([System.Management.Automation.PSTypeName]'CodexSolRunnerV4').Type) {
    Add-Type -TypeDefinition @"
using System;
using System.Diagnostics;
using System.IO;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading;
using System.Threading.Tasks;

public static class CodexSolRunnerV4 {
    public sealed class RunResult {
        public int ExitCode;
        public bool TimedOut;
        public string TimeoutReason;
        public bool KillFailed;
        public string SessionId;
    }

    private static readonly Regex SessionIdRegex = new Regex(@"^\s*session id:\s*([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12})\s*$", RegexOptions.Compiled);

    public static RunResult Run(string exePath, string workDir, string[] args, string promptText, int timeoutSec, int idleTimeoutSec) {
        var utf8 = new UTF8Encoding(false);
        var psi = new ProcessStartInfo {
            FileName = exePath,
            WorkingDirectory = workDir,
            UseShellExecute = false,
            RedirectStandardInput = true,
            RedirectStandardOutput = true,
            RedirectStandardError = true,
            StandardOutputEncoding = utf8,
            StandardErrorEncoding = utf8
        };
        foreach (var a in args) psi.ArgumentList.Add(a);

        var res = new RunResult();
        using (var proc = new Process { StartInfo = psi }) {
            proc.Start();
            // Monotonic clock (immune to wall-clock adjustments)
            long startStamp = Stopwatch.GetTimestamp();
            long lastActivityStamp = startStamp;
            double freq = (double)Stopwatch.Frequency;
            string capturedId = null;

            var outTask = Task.Run(() => {
                try {
                    string line;
                    while ((line = proc.StandardOutput.ReadLine()) != null) {
                        Interlocked.Exchange(ref lastActivityStamp, Stopwatch.GetTimestamp());
                        Console.Out.WriteLine(line);
                    }
                } catch {}
            });

            var errTask = Task.Run(() => {
                try {
                    string line;
                    int errLineCount = 0;
                    while ((line = proc.StandardError.ReadLine()) != null) {
                        Interlocked.Exchange(ref lastActivityStamp, Stopwatch.GetTimestamp());
                        errLineCount++;
                        // Capture session id ONLY from the Codex CLI startup banner (first 25 stderr lines)
                        if (capturedId == null && errLineCount <= 25) {
                            var m = SessionIdRegex.Match(line);
                            if (m.Success) capturedId = m.Groups[1].Value.ToLowerInvariant();
                        }
                        Console.Error.WriteLine(line);
                    }
                } catch {}
            });

            var inTask = Task.Run(() => {
                try {
                    using (var sw = new StreamWriter(proc.StandardInput.BaseStream, utf8)) {
                        sw.Write(promptText);
                        sw.Flush();
                    }
                } catch {}
            });

            while (!proc.WaitForExit(1000)) {
                long nowStamp = Stopwatch.GetTimestamp();
                double elapsedSec = (nowStamp - startStamp) / freq;
                double idleSec = (nowStamp - Interlocked.Read(ref lastActivityStamp)) / freq;
                if (timeoutSec > 0 && elapsedSec >= timeoutSec) {
                    res.TimedOut = true;
                    res.TimeoutReason = "wall-clock limit (" + timeoutSec + "s)";
                    break;
                }
                if (idleTimeoutSec > 0 && idleSec >= idleTimeoutSec) {
                    res.TimedOut = true;
                    res.TimeoutReason = "idle/no-output hang limit (" + idleTimeoutSec + "s)";
                    break;
                }
            }

            if (res.TimedOut) {
                try { proc.Kill(true); }
                catch { res.KillFailed = true; }
                try { proc.WaitForExit(3000); } catch {}
                res.ExitCode = 124;
            } else {
                Task.WaitAll(new[] { inTask, outTask, errTask }, 5000);
                res.ExitCode = proc.ExitCode;
            }
            res.SessionId = capturedId;
        }
        return res;
    }

    public static bool AppendOwnedSessionSerialized(string regPath, string uuid) {
        try {
            using (var mutex = new Mutex(false, @"Local\CodexSolOwnedSessionsMutex")) {
                bool acquired = false;
                try {
                    try { acquired = mutex.WaitOne(5000); }
                    catch (AbandonedMutexException) { acquired = true; }
                    if (!acquired) return false;
                    if (File.Exists(regPath) && (File.GetAttributes(regPath) & FileAttributes.ReparsePoint) != 0) return false;
                    File.AppendAllText(regPath, uuid + "\n", new UTF8Encoding(false));
                    return true;
                } catch {
                    return false;
                } finally {
                    if (acquired) { try { mutex.ReleaseMutex(); } catch {} }
                }
            }
        } catch {
            return false;
        }
    }
}
"@
}

$finalExitCode = 1
try {
    $runRes = [CodexSolRunnerV4]::Run($codexExe, $WorkDir, $argsList.ToArray(), $promptText, $TimeoutSec, $IdleTimeoutSec)
    $finalExitCode = $runRes.ExitCode

    # ONLY register newly created codex-sol sessions whose UUID was explicitly emitted in the CLI banner
    if ((-not $SessionId) -and $runRes.SessionId) {
        $regPath = Join-Path $env:USERPROFILE ".codex\.codex-sol-owned-sessions.txt"
        $okReg = [CodexSolRunnerV4]::AppendOwnedSessionSerialized($regPath, $runRes.SessionId)
        if (-not $okReg) {
            [Console]::Error.WriteLine("[codex-sol] WARNING: Failed to record owned session UUID $($runRes.SessionId) to registry.")
        }
    }

    # Publish handoff file atomically ONLY on exit 0
    if ($runRes.ExitCode -eq 0 -and (Test-Path -LiteralPath $tempOutputFile -PathType Leaf)) {
        [System.IO.File]::Move($tempOutputFile, $OutputFile, $true)
    } else {
        if ($runRes.TimedOut) {
            $killNote = if ($runRes.KillFailed) { "termination attempt reported error" } else { "worker process tree terminated" }
            [Console]::Error.WriteLine("[codex-sol] Timeout reached: $($runRes.TimeoutReason); $killNote (exit 124).")
            $finalExitCode = 124
        } elseif ($runRes.ExitCode -eq 0) {
            [Console]::Error.WriteLine("[codex-sol] ERROR: Worker exited 0 but did not write expected handoff file.")
            $finalExitCode = 2
        }
    }
} finally {
    if (Test-Path -LiteralPath $tempOutputFile -PathType Leaf) {
        try { [System.IO.File]::Delete($tempOutputFile) } catch {}
    }
}

exit $finalExitCode
