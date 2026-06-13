@echo off
chcp 65001 >nul
title Docker One-Click Kit - RUN
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0lib\menu.ps1"
if errorlevel 1 (
  echo.
  echo [!] A problem occurred. Please read the message above.
  pause
)
