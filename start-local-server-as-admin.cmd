@echo off
fltmc >nul 2>&1
if errorlevel 1 (
  echo Requesting administrator permission...
  powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -Verb RunAs -FilePath '%~f0'"
  exit /b
)
title Kindle Voyage Calendar Server
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\start-local-windows.ps1"
if errorlevel 1 goto failed
echo.
echo Server start finished. Keep Docker Desktop running.
pause
exit /b 0
:failed
echo.
echo Server start failed. Please send a screenshot of this window.
pause
exit /b 1
