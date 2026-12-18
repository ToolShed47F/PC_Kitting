@echo off
rem Kitting phase 3. Double-click to run.
rem Runs phase 3 as the signed-in user (no administrator). The window stays open to show the result.
cd /d "%~dp0"
powershell -NoExit -NoProfile -ExecutionPolicy Bypass -File "%~dp0Run-Kitting.ps1" -Phase 3
