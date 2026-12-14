# PC_Kitting: download the latest scripts to C:\Kitting and get ready to run them.
# Usage (PowerShell as Administrator):
#   irm https://toolshed47f.github.io/PC_Kitting/get.ps1 | iex
# (ASCII only on purpose, so it reads correctly on any PC.)

$ErrorActionPreference = 'Stop'
$zip  = Join-Path $env:TEMP 'kt.zip'
$work = Join-Path $env:TEMP 'kt'
$dest = 'C:\Kitting'

Write-Host 'Downloading PC_Kitting ...' -ForegroundColor Cyan
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
Invoke-WebRequest 'https://github.com/ToolShed47F/PC_Kitting/archive/refs/heads/main.zip' -OutFile $zip -UseBasicParsing

if (Test-Path $work) { Remove-Item $work -Recurse -Force }
Expand-Archive $zip $work -Force
New-Item $dest -ItemType Directory -Force | Out-Null
Copy-Item (Join-Path $work 'PC_Kitting-main\*') $dest -Recurse -Force
Remove-Item $zip, $work -Recurse -Force -ErrorAction SilentlyContinue

# Allow scripts in this window only, and remove the "downloaded from the internet" mark
Set-ExecutionPolicy -Scope Process Bypass -Force
Get-ChildItem $dest -Recurse | Unblock-File
Set-Location $dest

Write-Host "Done: $dest" -ForegroundColor Green
Get-ChildItem $dest -Filter *.ps1 | Where-Object Name -ne 'get.ps1' | Select-Object -ExpandProperty Name
