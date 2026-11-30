@echo off
setlocal
set "CODEX_EXE="
for /f "usebackq delims=" %%I in (`powershell -NoProfile -Command "$p = Get-Command codex.exe -ErrorAction SilentlyContinue; if ($p) { $p.Source } else { $pkg = Get-AppxPackage OpenAI.Codex -ErrorAction SilentlyContinue | Sort-Object Version -Descending | Select-Object -First 1; if ($pkg) { $c = Join-Path $pkg.InstallLocation 'app\resources\codex.exe'; if (Test-Path -LiteralPath $c) { $c } } }"`) do (
    if exist "%%I" set "CODEX_EXE=%%I"
)
if not exist "%CODEX_EXE%" (
    echo [codex.cmd] Could not locate codex.exe on PATH or in OpenAI.Codex AppX package. >&2
    exit /b 1
)
"%CODEX_EXE%" %*
exit /b %ERRORLEVEL%
