@echo off
chcp 65001 >nul
title Docker One-Click Kit - UNINSTALL
rem --- self-elevate: go straight to UAC on double-click (no extra Enter) ---
if "%~1"=="elevated" goto run
net session >nul 2>&1
if %errorlevel%==0 goto run
powershell -NoProfile -Command "try { Start-Process -FilePath '%~f0' -ArgumentList 'elevated' -Verb RunAs } catch { exit 1 }"
if errorlevel 1 (
  echo.
  echo [!] Admin permission was declined.
  echo     Right-click this file and choose 'Run as administrator'.
  pause
)
exit /b
:run
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0lib\uninstall.ps1"
if errorlevel 1 (
  echo.
  echo [!] A problem occurred. Please read the message above.
  pause
)
