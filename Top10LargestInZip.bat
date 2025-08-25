@echo off
REM Double-click this file to pick a ZIP and see the top 10 largest entries.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Top10LargestInZip.ps1"
pause
