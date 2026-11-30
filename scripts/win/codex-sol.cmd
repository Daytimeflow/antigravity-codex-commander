@echo off
pwsh -NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "%~dp0codex-sol.ps1" %*
exit /b %ERRORLEVEL%
