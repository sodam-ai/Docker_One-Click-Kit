@echo off
chcp 65001 >nul
title Docker One-Click Kit - Start Here
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0lib\welcome.ps1"
if errorlevel 1 (
  echo.
  echo [!] A problem occurred. Please read the message above.
  pause
)
