@echo off
rem Kitting phase 1. Double-click to run.
rem Opens Windows Terminal as administrator (UAC prompt) and runs phase 1. The window stays open to show the result.
rem If Windows Terminal is not installed, the classic PowerShell window is used instead.
powershell -NoProfile -Command "$a = '-NoExit -NoProfile -ExecutionPolicy Bypass -File \"%~dp0Run-Kitting.ps1\" -Phase 1'; if (Get-Command wt.exe -ErrorAction SilentlyContinue) { Start-Process wt.exe -Verb RunAs -ArgumentList ('-d \"%~dp0.\" powershell ' + $a) } else { Start-Process powershell -Verb RunAs -ArgumentList $a }"
