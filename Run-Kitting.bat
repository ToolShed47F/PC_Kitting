@echo off
cd /d "%~dp0"
powershell -NoProfile -Command "Set-ExecutionPolicy -Scope Process Bypass -Force; & '%~dp0Run-Kitting.ps1'"
