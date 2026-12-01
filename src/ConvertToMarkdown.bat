@echo off
setlocal

REM Helper script for easier scheduling/running via Task Scheduler or direct execution

cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0ConvertToMarkdown.ps1" %*
exit /b %ERRORLEVEL%