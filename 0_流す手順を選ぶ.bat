@echo off
rem Choose which kitting steps to run. Up/Down to move, Space to turn on/off, Enter to save, Esc to cancel.
rem The choice is saved next to this file and Run-Kitting skips the steps that are off.
cd /d "%~dp0"
powershell -NoExit -NoProfile -ExecutionPolicy Bypass -File "%~dp0Select-KittingSteps.ps1"
