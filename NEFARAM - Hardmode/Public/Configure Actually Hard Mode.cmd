@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0AHM-Setup\Configure-InstalledSettings.ps1"
if errorlevel 1 echo Setup failed. Read the message above before continuing.
pause
