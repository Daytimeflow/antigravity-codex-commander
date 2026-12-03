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

$ModelAliases = @{
    "sol"   = "gpt-6.2-sol"
    "terra" = "gpt-6.1-terra"
    "luna"  = "gpt-6-luna"
}
function Resolve-ModelName([string]$RawModel) {
    $cleaned = if ($null -eq $RawModel) { "" } else { $RawModel.Trim() }
    if (-not $cleaned) { Fail-Fast "Model name must not be empty." }
    $key = $cleaned.ToLowerInvariant()
    if ($ModelAliases.ContainsKey($key)) { return $ModelAliases[$key] }
    return $cleaned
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

$Model = Resolve-ModelName $Model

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
$existingOutItem = Get-Item -LiteralPath $OutputFile -Force -ErrorAction SilentlyContinue
if ($existingOutItem -and (($existingOutItem.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0)) {
    Fail-Fast "OutputFile must not be a symlink or reparse point: $OutputFile"
}

# Compiled C# runner & path-identity helper:
# - Checks physical file identity (handles case-insensitivity, junctions, symlinks, hard links)
# - Streams stdout/stderr by raw byte chunks so any flushed output refreshes idle timer (no newline required)
# - Starts stdout/stderr readers AND async stdin writer simultaneously from t=0
# - Enforces monotonic wall-clock + idle timeouts and captures exact session id from stderr banner
if (-not ([System.Management.Automation.PSTypeName]'CodexSolRunnerV5').Type) {
    Add-Type -TypeDefinition @"
using System;
using System.Diagnostics;
using System.IO;
using System.Runtime.InteropServices;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading;
using System.Threading.Tasks;
using Microsoft.Win32.SafeHandles;

public static class CodexSolRunnerV5 {
    public sealed class RunResult {
        public int ExitCode;
        public bool TimedOut;
        public string TimeoutReason;
        public bool KillFailed;
        public string SessionId;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct BY_HANDLE_FILE_INFORMATION {
        public uint FileAttributes;
        public System.Runtime.InteropServices.ComTypes.FILETIME CreationTime;
        public System.Runtime.InteropServices.ComTypes.FILETIME LastAccessTime;
        public System.Runtime.InteropServices.ComTypes.FILETIME LastWriteTime;
        public uint VolumeSerialNumber;
        public uint FileSizeHigh;
        public uint FileSizeLow;
        public uint NumberOfLinks;
        public uint FileIndexHigh;
        public uint FileIndexLow;
    }

    [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
    private static extern SafeFileHandle CreateFile(
        string lpFileName,
        uint dwDesiredAccess,
        uint dwShareMode,
        IntPtr lpSecurityAttributes,
        uint dwCreationDisposition,
        uint dwFlagsAndAttributes,
        IntPtr hTemplateFile);

    [DllImport("kernel32.dll", SetLastError = true)]
    private static extern bool GetFileInformationByHandle(
        SafeFileHandle hFile,
        out BY_HANDLE_FILE_INFORMATION lpFileInformation);

    private static bool TryGetFileId(string path, out uint vol, out uint hi, out uint lo) {
        vol = 0; hi = 0; lo = 0;
        const uint FILE_SHARE_ALL = 0x1 | 0x2 | 0x4;
        const uint OPEN_EXISTING = 3;
        const uint FILE_FLAG_BACKUP_SEMANTICS = 0x02000000;
        using (var handle = CreateFile(path, 0, FILE_SHARE_ALL, IntPtr.Zero, OPEN_EXISTING, FILE_FLAG_BACKUP_SEMANTICS, IntPtr.Zero)) {
            if (handle == null || handle.IsInvalid) return false;
            BY_HANDLE_FILE_INFORMATION info;
            if (!GetFileInformationByHandle(handle, out info)) return false;
            vol = info.VolumeSerialNumber;
            hi = info.FileIndexHigh;
            lo = info.FileIndexLow;
            return true;
        }
    }

    public static bool IsSameFile(string pathA, string pathB) {
        if (string.IsNullOrEmpty(pathA) || string.IsNullOrEmpty(pathB)) return false;
        try {
            string fullA = Path.GetFullPath(pathA);
            string fullB = Path.GetFullPath(pathB);
            if (StringComparer.OrdinalIgnoreCase.Equals(fullA, fullB)) return true;
            if (File.Exists(fullA) && File.Exists(fullB)) {
                uint vA, hA, lA, vB, hB, lB;
                if (TryGetFileId(fullA, out vA, out hA, out lA) && TryGetFileId(fullB, out vB, out hB, out lB)) {
                    return vA == vB && hA == hB && lA == lB;
                }
            }
        } catch {}
        return false;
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
                    var stream = proc.StandardOutput.BaseStream;
                    var decoder = utf8.GetDecoder();
                    var byteBuf = new byte[4096];
                    var charBuf = new char[utf8.GetMaxCharCount(byteBuf.Length) + 4];
                    int n;
                    while ((n = stream.Read(byteBuf, 0, byteBuf.Length)) > 0) {
                        Interlocked.Exchange(ref lastActivityStamp, Stopwatch.GetTimestamp());
                        int chars = decoder.GetChars(byteBuf, 0, n, charBuf, 0, false);
                        if (chars > 0) {
                            Console.Out.Write(charBuf, 0, chars);
                            Console.Out.Flush();
                        }
                    }
                    int tail = decoder.GetChars(byteBuf, 0, 0, charBuf, 0, true);
                    if (tail > 0) {
                        Console.Out.Write(charBuf, 0, tail);
                        Console.Out.Flush();
                    }
                } catch {}
            });

            var errTask = Task.Run(() => {
                try {
                    var stream = proc.StandardError.BaseStream;
                    var decoder = utf8.GetDecoder();
                    var byteBuf = new byte[4096];
                    var charBuf = new char[utf8.GetMaxCharCount(byteBuf.Length) + 4];
                    var lineBuf = new StringBuilder();
                    bool lineTooLong = false;
                    int errLineCount = 0;

                    Action<string> inspectBannerLine = (rawLine) => {
                        errLineCount++;
                        if (capturedId == null && errLineCount <= 25 && !lineTooLong) {
                            var m = SessionIdRegex.Match(rawLine.TrimEnd('\r'));
                            if (m.Success) capturedId = m.Groups[1].Value.ToLowerInvariant();
                        }
                    };

                    int n;
                    while ((n = stream.Read(byteBuf, 0, byteBuf.Length)) > 0) {
                        Interlocked.Exchange(ref lastActivityStamp, Stopwatch.GetTimestamp());
                        int chars = decoder.GetChars(byteBuf, 0, n, charBuf, 0, false);
                        if (chars > 0) {
                            if (capturedId == null && errLineCount < 25) {
                                for (int i = 0; i < chars; i++) {
                                    char c = charBuf[i];
                                    if (c == '\n') {
                                        inspectBannerLine(lineBuf.ToString());
                                        lineBuf.Clear();
                                        lineTooLong = false;
                                        if (capturedId != null || errLineCount >= 25) break;
                                    } else if (!lineTooLong) {
                                        if (lineBuf.Length < 1024) {
                                            lineBuf.Append(c);
                                        } else {
                                            lineTooLong = true;
                                            lineBuf.Clear();
                                        }
                                    }
                                }
                            }
                            Console.Error.Write(charBuf, 0, chars);
                            Console.Error.Flush();
                        }
                    }
                    int tail = decoder.GetChars(byteBuf, 0, 0, charBuf, 0, true);
                    if (tail > 0) {
                        if (capturedId == null && errLineCount < 25 && !lineTooLong) {
                            for (int i = 0; i < tail; i++) {
                                if (lineBuf.Length < 1024) lineBuf.Append(charBuf[i]);
                            }
                        }
                        Console.Error.Write(charBuf, 0, tail);
                        Console.Error.Flush();
                    }
                    if (capturedId == null && errLineCount < 25 && lineBuf.Length > 0) {
                        inspectBannerLine(lineBuf.ToString());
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

            while (!proc.WaitForExit(500)) {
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

if ([CodexSolRunnerV5]::IsSameFile($OutputFile, $PromptFile)) {
    Fail-Fast "OutputFile must not point to the same file as PromptFile: $OutputFile"
}
foreach ($img in $ImageResolved) {
    if ([CodexSolRunnerV5]::IsSameFile($OutputFile, $img)) {
        Fail-Fast "OutputFile must not point to the same file as a reference image: $OutputFile"
    }
}

# Resolve explicit env override first, then newest OpenAI.Codex bundled codex.exe, then PATH
$codexExe = $null
if ($env:CODEX_CLI_BIN -and (Test-Path -LiteralPath $env:CODEX_CLI_BIN -PathType Leaf)) {
    $codexExe = $env:CODEX_CLI_BIN
}
if (-not $codexExe) {
    try {
        $pkg = Get-AppxPackage OpenAI.Codex -ErrorAction SilentlyContinue | Sort-Object Version -Descending | Select-Object -First 1
        if ($pkg) {
            $candidate = Join-Path $pkg.InstallLocation "app\resources\codex.exe"
            if (Test-Path -LiteralPath $candidate -PathType Leaf) {
                $codexExe = $candidate
            }
        }
    } catch {}
}
if (-not $codexExe) {
    $cmd = Get-Command codex.exe -ErrorAction SilentlyContinue
    if ($cmd) {
        $codexExe = $cmd.Source
    }
}
if (-not $codexExe) {
    Fail-Fast "Could not locate codex.exe in CODEX_CLI_BIN, OpenAI.Codex AppX package, or PATH."
}

$promptText = [System.IO.File]::ReadAllText($PromptFile, $utf8NoBom)

$outParent = Split-Path -Parent $OutputFile
if ($outParent -and -not (Test-Path -LiteralPath $outParent)) {
    New-Item -ItemType Directory -Path $outParent -Force | Out-Null
}

$devInstructions = if ($AllowSubagents) {
    "You are an execution worker reporting to an external commander. Follow the task brief strictly, stay within assigned file ownership, do not guess architectural changes outside scope, use non-interactive flags for all commands, and stop once DONE CRITERIA are satisfied."
} else {
    "You are a direct execution worker reporting to an external commander. Do not spawn subagents. Follow the task brief strictly, stay within assigned file ownership, use non-interactive flags for all commands, avoid infinite retry loops (max 2 attempts per failing approach, then stop and report BLOCKER), and stop once DONE CRITERIA are satisfied."
}

# Worktree automatically implies persisted session (Codex CLI forbids --worktree + --ephemeral)
$useEphemeral = (-not $SessionId) -and (-not $Persist) -and (-not $Worktree)

# Write to a unique per-run temp file and atomically publish to OutputFile ONLY on exit 0
# (never delete an existing OutputFile before launch so failed/aborted runs never lose files)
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

$finalExitCode = 1
try {
    $runRes = [CodexSolRunnerV5]::Run($codexExe, $WorkDir, $argsList.ToArray(), $promptText, $TimeoutSec, $IdleTimeoutSec)
    $finalExitCode = $runRes.ExitCode

    # ONLY register newly created codex-sol sessions whose UUID was explicitly emitted in the CLI banner
    if ((-not $SessionId) -and $runRes.SessionId) {
        $codexHome = if ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path $env:USERPROFILE ".codex" }
        $regPath = Join-Path $codexHome ".codex-sol-owned-sessions.txt"
        $okReg = [CodexSolRunnerV5]::AppendOwnedSessionSerialized($regPath, $runRes.SessionId)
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
