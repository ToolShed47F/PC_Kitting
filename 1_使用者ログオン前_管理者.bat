@echo off
rem Kitting phase 1. Double-click to run.
rem Opens PowerShell as administrator (UAC prompt) and runs phase 1. The window stays open to show the result.
powershell -NoProfile -Command "Start-Process powershell -Verb RunAs -ArgumentList '-NoExit -NoProfile -ExecutionPolicy Bypass -File \"%~dp0Run-Kitting.ps1\" -Phase 1'"
