^+q::

SetTitleMatchMode, 2

If WinExist("ahk_exe AutoHotkey.exe")
{
    WinActivate, ahk_exe AutoHotkey.exe
    WinWaitActive, ahk_exe AutoHotkey.exe
}
else
{
    Run, -Ahk Apps-\CodeQuickTester\CodeQuickTester.ahk
    ;Run, CodeQuickTester.ahk
    ;WinWait, ahk_exe chrome.exe
    ;WinActivate, ahk_exe chrome.exe
    ;WinWaitActive, ahk_exe chrome.exe
}

return