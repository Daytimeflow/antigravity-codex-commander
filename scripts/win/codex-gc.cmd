@echo off
pwsh -NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "%~dp0codex-gc.ps1" %*
exit /b %ERRORLEVEL%
