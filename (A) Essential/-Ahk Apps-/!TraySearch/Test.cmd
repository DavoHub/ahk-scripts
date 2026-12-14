@echo off
setlocal
cd /d "%~dp0"
set "TRAY_FRAMEWORK=%WINDIR%\Microsoft.NET\Framework64\v4.0.30319"
if not exist "%TRAY_FRAMEWORK%\csc.exe" set "TRAY_FRAMEWORK=%WINDIR%\Microsoft.NET\Framework\v4.0.30319"
"%TRAY_FRAMEWORK%\csc.exe" /nologo /target:exe /out:tests\CoreTests.exe /r:System.Drawing.dll SearchCore.cs tests\CoreTests.cs
if errorlevel 1 (
  pause
  exit /b 1
)
tests\CoreTests.exe
set "TRAY_TEST_RESULT=%ERRORLEVEL%"
pause
exit /b %TRAY_TEST_RESULT%
