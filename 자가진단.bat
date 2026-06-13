@echo off
chcp 65001 >nul
title Docker One-Click Kit - Self Check
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0lib\selfcheck.ps1"
if errorlevel 1 (
  echo.
  echo [!] A problem occurred. Please read the message above.
  pause
)
