@echo off
title MVu Preview Site - Publish
cd /d "%~dp0"
where pwsh >nul 2>nul
if not errorlevel 1 (
    pwsh -NoProfile -ExecutionPolicy Bypass -File "%~dp0publish.ps1"
) else (
    powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0publish.ps1"
)
echo.
pause
