@echo off
setlocal
cd /d "%~dp0"
if not exist "%~dp0TraySearch.exe" (
  call "%~dp0Build.cmd"
  if errorlevel 1 exit /b 1
)
start "" "%~dp0TraySearch.exe" --restart
