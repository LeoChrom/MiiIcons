@echo off
setlocal
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -STA -NoProfile -File "%~dp0Console\MiiIcons.ps1"
if errorlevel 1 pause
