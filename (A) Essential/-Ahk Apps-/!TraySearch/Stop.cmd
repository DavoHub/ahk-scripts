@echo off
setlocal
if exist "%~dp0TraySearch.exe" (
  start "" /wait "%~dp0TraySearch.exe" --stop
)
