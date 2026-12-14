@echo off
setlocal
cd /d "%~dp0"
set "TRAY_FRAMEWORK=%WINDIR%\Microsoft.NET\Framework64\v4.0.30319"
if not exist "%TRAY_FRAMEWORK%\csc.exe" set "TRAY_FRAMEWORK=%WINDIR%\Microsoft.NET\Framework\v4.0.30319"
if not exist "%TRAY_FRAMEWORK%\csc.exe" (
  echo Windows' .NET Framework compiler could not be found.
  echo This helper requires .NET Framework 4.8 on Windows 10 or 11.
  pause
  exit /b 1
)
"%TRAY_FRAMEWORK%\csc.exe" /nologo /target:winexe /platform:anycpu /optimize+ /warn:4 /win32manifest:app.manifest /out:TraySearch.exe /r:System.dll /r:System.Core.dll /r:System.Drawing.dll /r:System.Windows.Forms.dll /r:"%TRAY_FRAMEWORK%\WPF\WindowsBase.dll" /r:"%TRAY_FRAMEWORK%\WPF\UIAutomationClient.dll" /r:"%TRAY_FRAMEWORK%\WPF\UIAutomationTypes.dll" Program.cs Native.cs SearchCore.cs TrayReader.cs KeyboardCapture.cs SearchOverlay.cs ScriptActions.cs NativeContextMenu.cs
if errorlevel 1 (
  echo.
  echo Build failed. If Tray Search is running, use Stop.cmd first.
  echo Keep the error text above when reporting the problem.
  pause
  exit /b 1
)
echo Built TraySearch.exe.
