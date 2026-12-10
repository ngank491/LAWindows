@echo off
rem Mo LAWindows. Script se tu xin quyen Administrator (UAC).
start "" powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File "%~dp0LAWindows.ps1"
