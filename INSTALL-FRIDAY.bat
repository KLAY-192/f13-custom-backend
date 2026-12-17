@echo off
title Friday Installer
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\install-local.ps1"
if errorlevel 1 (
  echo.
  echo Friday installation did not complete.
  pause
)
